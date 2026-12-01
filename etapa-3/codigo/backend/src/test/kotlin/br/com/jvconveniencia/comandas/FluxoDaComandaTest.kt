package br.com.jvconveniencia.comandas

import br.com.jvconveniencia.comandas.repositorio.ComandaRepositorio
import br.com.jvconveniencia.comandas.repositorio.ContaRepositorio
import br.com.jvconveniencia.comandas.repositorio.ProdutoRepositorio
import com.fasterxml.jackson.databind.ObjectMapper
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.http.MediaType
import org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.jwt
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.patch
import org.springframework.test.web.servlet.post
import java.math.BigDecimal
import java.util.UUID

/**
 * Testes de aceitação do Etapa 3 que já podem rodar automaticamente.
 * Cada teste usa um cartão (comanda) diferente para não interferir nos outros.
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class FluxoDaComandaTest {

    @Autowired lateinit var mvc: MockMvc
    @Autowired lateinit var json: ObjectMapper
    @Autowired lateinit var comandas: ComandaRepositorio
    @Autowired lateinit var contas: ContaRepositorio
    @Autowired lateinit var produtos: ProdutoRepositorio

    private val socia = jwt().jwt { it.subject("socia") }

    private fun codigo(numero: Int): UUID = comandas.findByNumero(numero.toShort())!!.codigoQr

    private fun abrirConta(numero: Int): Long {
        val resposta = mvc.post("/api/painel/comandas/$numero/abrir") { with(socia) }
            .andExpect { status { isCreated() } }
            .andReturn().response.contentAsString
        return json.readTree(resposta).get("id").asLong()
    }

    private fun pedir(numero: Int, vararg itens: Pair<Long, Int>) =
        mvc.post("/api/publico/comandas/${codigo(numero)}/pedidos") {
            contentType = MediaType.APPLICATION_JSON
            content = json.writeValueAsString(
                mapOf("itens" to itens.map { mapOf("produtoId" to it.first, "quantidade" to it.second) }),
            )
        }

    @Test
    fun `CT07 painel nao abre sem login`() {
        mvc.get("/api/painel/contas").andExpect { status { isUnauthorized() } }
    }

    @Test
    fun `CT06 cartao sem conta aberta nao aceita pedido`() {
        val produto = produtos.listarAtivos().first()
        pedir(10, produto.id!! to 1).andExpect { status { isConflict() } }
    }

    @Test
    fun `cardapio abre pelo QR Code e mostra se a conta esta aberta`() {
        mvc.get("/api/publico/comandas/${codigo(11)}").andExpect {
            status { isOk() }
            jsonPath("$.numero") { value(11) }
            jsonPath("$.contaAberta") { value(false) }
            jsonPath("$.cardapio[0].produtos[0].nome") { exists() }
        }
    }

    @Test
    fun `QR Code desconhecido retorna 404`() {
        mvc.get("/api/publico/comandas/${UUID.randomUUID()}").andExpect { status { isNotFound() } }
    }

    @Test
    fun `nao abre a mesma comanda duas vezes`() {
        abrirConta(12)
        mvc.post("/api/painel/comandas/12/abrir") { with(socia) }.andExpect { status { isConflict() } }
    }

    @Test
    fun `CT05 CT06 e CT13 fluxo completo de uma noite`() {
        val (a, b) = produtos.listarAtivos().take(2)
        val contaId = abrirConta(3)

        // Cliente pede 2 de A e 1 de B pelo celular
        pedir(3, a.id!! to 2, b.id!! to 1).andExpect { status { isCreated() } }

        // Atendente lança 1 de A manualmente (cliente sem celular)
        mvc.post("/api/painel/contas/$contaId/pedidos") {
            with(socia)
            contentType = MediaType.APPLICATION_JSON
            content = """{"itens":[{"produtoId":${a.id},"quantidade":1}]}"""
        }.andExpect { status { isCreated() } }

        val detalhe = json.readTree(
            mvc.get("/api/painel/contas/$contaId") { with(socia) }.andReturn().response.contentAsString,
        )
        val itens = detalhe.get("itens")
        assertEquals(3, itens.size())
        val totalEsperado = a.preco.multiply(BigDecimal(3)).add(b.preco)
        assertEquals(0, totalEsperado.compareTo(detalhe.get("total").decimalValue()))

        // Marca o primeiro item como entregue
        val primeiro = itens[0].get("id").asLong()
        mvc.patch("/api/painel/itens/$primeiro/entregue") {
            with(socia)
            contentType = MediaType.APPLICATION_JSON
            content = """{"entregue":true}"""
        }.andExpect { status { isOk() } }

        // Cancela o item B, pedido por engano (CT13)
        val itemB = itens.first { it.get("produto").asText() == b.nome }.get("id").asLong()
        mvc.patch("/api/painel/itens/$itemB/cancelar") { with(socia) }.andExpect { status { isOk() } }

        // Fecha a conta: o total ignora o item cancelado (CT05)
        val fechamento = json.readTree(
            mvc.post("/api/painel/contas/$contaId/fechar") { with(socia) }
                .andExpect { status { isOk() } }
                .andReturn().response.contentAsString,
        )
        assertEquals(0, a.preco.multiply(BigDecimal(3)).compareTo(fechamento.get("total").decimalValue()))
        assertEquals(2, fechamento.get("quantidadeItens").asInt())

        // Depois do fechamento, o mesmo QR Code não lança mais pedidos (CT06)
        pedir(3, a.id!! to 1).andExpect { status { isConflict() } }
        assertEquals(null, contas.buscarAbertaDaComanda(comandas.findByNumero(3)!!.id!!))
    }

    @Test
    fun `CT08 produto desativado sai do cardapio e nao pode ser pedido`() {
        val produto = produtos.listarAtivos().last()
        abrirConta(14)
        mvc.patch("/api/painel/produtos/${produto.id}/ativo") {
            with(socia)
            contentType = MediaType.APPLICATION_JSON
            content = """{"ativo":false}"""
        }.andExpect { status { isOk() } }

        pedir(14, produto.id!! to 1).andExpect { status { isConflict() } }

        mvc.patch("/api/painel/produtos/${produto.id}/ativo") {
            with(socia)
            contentType = MediaType.APPLICATION_JSON
            content = """{"ativo":true}"""
        }.andExpect { status { isOk() } }
    }

    @Test
    fun `cartao perdido ganha novo QR e o antigo deixa de funcionar`() {
        val antigo = codigo(15)
        val id = comandas.findByNumero(15)!!.id!!
        mvc.post("/api/painel/comandas/$id/novo-codigo") { with(socia) }.andExpect { status { isOk() } }
        mvc.get("/api/publico/comandas/$antigo").andExpect { status { isNotFound() } }
    }

    @Test
    fun `login devolve token com usuario inicial`() {
        mvc.post("/api/auth/login") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"login":"socia","senha":"teste123"}"""
        }.andExpect {
            status { isOk() }
            jsonPath("$.token") { exists() }
        }
        mvc.post("/api/auth/login") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"login":"socia","senha":"errada"}"""
        }.andExpect { status { isUnauthorized() } }
    }
}
