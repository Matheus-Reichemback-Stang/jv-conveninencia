package br.com.jvconveniencia.comandas.web

import br.com.jvconveniencia.comandas.dominio.Comanda
import br.com.jvconveniencia.comandas.dominio.Conta
import br.com.jvconveniencia.comandas.dominio.ItemPedido
import br.com.jvconveniencia.comandas.dominio.Produto
import jakarta.validation.Valid
import jakarta.validation.constraints.DecimalMin
import jakarta.validation.constraints.Max
import jakarta.validation.constraints.Min
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.NotEmpty
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Size
import java.math.BigDecimal
import java.time.OffsetDateTime
import java.util.UUID

// ---------- entrada

data class LoginReq(
    @field:NotBlank val login: String,
    @field:NotBlank val senha: String,
)

data class ItemReq(
    @field:NotNull val produtoId: Long,
    @field:Min(1) @field:Max(20) val quantidade: Int,
)

data class NovoPedidoReq(
    @field:NotEmpty(message = "O pedido precisa ter pelo menos um item.")
    @field:Valid
    val itens: List<ItemReq>,
)

data class EntregueReq(val entregue: Boolean = true)

data class AtivoReq(val ativo: Boolean)

data class ProdutoReq(
    @field:NotNull val categoriaId: Long?,
    @field:NotBlank @field:Size(max = 80) val nome: String,
    @field:Size(max = 200) val descricao: String? = null,
    @field:NotNull @field:DecimalMin("0.00") val preco: BigDecimal?,
)

data class CategoriaReq(
    @field:NotBlank @field:Size(max = 60) val nome: String,
    val ordem: Int = 0,
)

// ---------- saída

data class TokenDto(val token: String, val nome: String)

data class ProdutoDto(
    val id: Long,
    val categoriaId: Long,
    val categoria: String,
    val nome: String,
    val descricao: String?,
    val preco: BigDecimal,
    val ativo: Boolean,
) {
    companion object {
        fun de(p: Produto) = ProdutoDto(p.id!!, p.categoria.id!!, p.categoria.nome, p.nome, p.descricao, p.preco, p.ativo)
    }
}

data class CategoriaDto(val id: Long, val nome: String, val ordem: Int)

data class CategoriaCardapioDto(val id: Long, val nome: String, val produtos: List<ProdutoDto>)

data class ComandaPublicaDto(
    val numero: Int,
    val contaAberta: Boolean,
    val cardapio: List<CategoriaCardapioDto>,
)

data class ItemDto(
    val id: Long,
    val produto: String,
    val quantidade: Int,
    val precoUnitario: BigDecimal,
    val subtotal: BigDecimal,
    val entregue: Boolean,
    val cancelado: Boolean,
    val origem: String,
    val pedidoEm: OffsetDateTime,
) {
    companion object {
        fun de(i: ItemPedido) = ItemDto(
            id = i.id!!,
            produto = i.produto.nome,
            quantidade = i.quantidade.toInt(),
            precoUnitario = i.precoUnitario,
            subtotal = i.subtotal(),
            entregue = i.entregue,
            cancelado = i.cancelado,
            origem = i.pedido.origem.name,
            pedidoEm = i.pedido.criadoEm,
        )
    }
}

data class ContaResumoDto(
    val id: Long,
    val numeroComanda: Int,
    val abertaEm: OffsetDateTime,
    val total: BigDecimal,
    val itensPendentes: Int,
) {
    companion object {
        fun de(c: Conta) = ContaResumoDto(c.id!!, c.comanda.numero.toInt(), c.abertaEm, c.total(), c.itensPendentes())
    }
}

data class ContaDetalheDto(
    val id: Long,
    val numeroComanda: Int,
    val abertaEm: OffsetDateTime,
    val fechadaEm: OffsetDateTime?,
    val total: BigDecimal,
    val itens: List<ItemDto>,
) {
    companion object {
        fun de(c: Conta) = ContaDetalheDto(
            id = c.id!!,
            numeroComanda = c.comanda.numero.toInt(),
            abertaEm = c.abertaEm,
            fechadaEm = c.fechadaEm,
            total = c.total(),
            itens = c.pedidos.flatMap { it.itens }.map { ItemDto.de(it) },
        )
    }
}

data class FechamentoDto(
    val contaId: Long,
    val numeroComanda: Int,
    val total: BigDecimal,
    val quantidadeItens: Int,
    val fechadaEm: OffsetDateTime,
)

data class CartaoDto(
    val id: Long,
    val numero: Int,
    val codigoQr: UUID,
    val ativa: Boolean,
    val contaAbertaId: Long?,
) {
    companion object {
        fun de(c: Comanda, contaAbertaId: Long?) = CartaoDto(c.id!!, c.numero.toInt(), c.codigoQr, c.ativa, contaAbertaId)
    }
}
