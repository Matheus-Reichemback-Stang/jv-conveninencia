package br.com.jvconveniencia.comandas.servico

import br.com.jvconveniencia.comandas.dominio.Categoria
import br.com.jvconveniencia.comandas.dominio.Comanda
import br.com.jvconveniencia.comandas.dominio.Conta
import br.com.jvconveniencia.comandas.dominio.ItemPedido
import br.com.jvconveniencia.comandas.dominio.OrigemPedido
import br.com.jvconveniencia.comandas.dominio.Pedido
import br.com.jvconveniencia.comandas.dominio.Produto
import br.com.jvconveniencia.comandas.dominio.Usuario
import br.com.jvconveniencia.comandas.repositorio.CategoriaRepositorio
import br.com.jvconveniencia.comandas.repositorio.ComandaRepositorio
import br.com.jvconveniencia.comandas.repositorio.ContaRepositorio
import br.com.jvconveniencia.comandas.repositorio.ItemPedidoRepositorio
import br.com.jvconveniencia.comandas.repositorio.PedidoRepositorio
import br.com.jvconveniencia.comandas.repositorio.ProdutoRepositorio
import br.com.jvconveniencia.comandas.repositorio.UsuarioRepositorio
import br.com.jvconveniencia.comandas.web.CartaoDto
import br.com.jvconveniencia.comandas.web.CategoriaCardapioDto
import br.com.jvconveniencia.comandas.web.CategoriaDto
import br.com.jvconveniencia.comandas.web.CategoriaReq
import br.com.jvconveniencia.comandas.web.ComandaPublicaDto
import br.com.jvconveniencia.comandas.web.ContaDetalheDto
import br.com.jvconveniencia.comandas.web.ContaResumoDto
import br.com.jvconveniencia.comandas.web.FechamentoDto
import br.com.jvconveniencia.comandas.web.ItemReq
import br.com.jvconveniencia.comandas.web.ProdutoDto
import br.com.jvconveniencia.comandas.web.ProdutoReq
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.time.OffsetDateTime
import java.util.UUID

/** Regra comum: montar um pedido com o preço atual de cada produto. */
@Service
class PedidoServico(
    private val produtoRepositorio: ProdutoRepositorio,
    private val pedidoRepositorio: PedidoRepositorio,
) {
    fun criar(conta: Conta, itens: List<ItemReq>, origem: OrigemPedido, usuario: Usuario?): Pedido {
        if (!conta.estaAberta()) {
            throw RegraNegocioException("A comanda ${conta.comanda.numero} está fechada. Chame a atendente.")
        }
        if (itens.isEmpty()) throw RegraNegocioException("O pedido precisa ter pelo menos um item.")

        val pedido = Pedido(conta = conta, origem = origem, usuario = usuario, criadoEm = OffsetDateTime.now())
        for (req in itens) {
            val produto = produtoRepositorio.findById(req.produtoId)
                .orElseThrow { NaoEncontradoException("Produto ${req.produtoId} não encontrado.") }
            if (!produto.ativo) throw RegraNegocioException("${produto.nome} não está disponível agora.")
            pedido.itens.add(
                ItemPedido(
                    pedido = pedido,
                    produto = produto,
                    quantidade = req.quantidade.toShort(),
                    precoUnitario = produto.preco,
                ),
            )
        }
        conta.pedidos.add(pedido)
        return pedidoRepositorio.save(pedido)
    }
}

/** O que o cliente faz pelo celular depois de ler o QR Code. */
@Service
class ClienteServico(
    private val comandaRepositorio: ComandaRepositorio,
    private val contaRepositorio: ContaRepositorio,
    private val produtoRepositorio: ProdutoRepositorio,
    private val pedidoServico: PedidoServico,
) {
    private fun comandaPorCodigo(codigo: UUID): Comanda {
        val comanda = comandaRepositorio.findByCodigoQr(codigo)
            ?: throw NaoEncontradoException("Cartão não reconhecido. Chame a atendente.")
        if (!comanda.ativa) throw RegraNegocioException("Este cartão está desativado. Chame a atendente.")
        return comanda
    }

    private fun contaAberta(comanda: Comanda): Conta =
        contaRepositorio.buscarAbertaDaComanda(comanda.id!!)
            ?: throw RegraNegocioException("A comanda ${comanda.numero} está fechada. Chame a atendente.")

    @Transactional(readOnly = true)
    fun abrirCardapio(codigo: UUID): ComandaPublicaDto {
        val comanda = comandaPorCodigo(codigo)
        val aberta = contaRepositorio.buscarAbertaDaComanda(comanda.id!!) != null
        val cardapio = produtoRepositorio.listarAtivos()
            .groupBy { it.categoria }
            .map { (cat, produtos) -> CategoriaCardapioDto(cat.id!!, cat.nome, produtos.map { ProdutoDto.de(it) }) }
        return ComandaPublicaDto(comanda.numero.toInt(), aberta, cardapio)
    }

    @Transactional
    fun fazerPedido(codigo: UUID, itens: List<ItemReq>): ContaDetalheDto {
        val conta = contaAberta(comandaPorCodigo(codigo))
        pedidoServico.criar(conta, itens, OrigemPedido.CLIENTE, null)
        return ContaDetalheDto.de(conta)
    }

    @Transactional(readOnly = true)
    fun meusPedidos(codigo: UUID): ContaDetalheDto = ContaDetalheDto.de(contaAberta(comandaPorCodigo(codigo)))
}

/** O que a sócia faz no painel. */
@Service
class PainelServico(
    private val comandaRepositorio: ComandaRepositorio,
    private val contaRepositorio: ContaRepositorio,
    private val itemPedidoRepositorio: ItemPedidoRepositorio,
    private val usuarioRepositorio: UsuarioRepositorio,
    private val pedidoServico: PedidoServico,
) {
    fun usuario(login: String): Usuario =
        usuarioRepositorio.findByLogin(login) ?: throw NaoEncontradoException("Usuário $login não encontrado.")

    private fun conta(id: Long): Conta =
        contaRepositorio.findById(id).orElseThrow { NaoEncontradoException("Conta $id não encontrada.") }

    private fun item(id: Long): ItemPedido =
        itemPedidoRepositorio.findById(id).orElseThrow { NaoEncontradoException("Item $id não encontrado.") }

    @Transactional(readOnly = true)
    fun contasAbertas(): List<ContaResumoDto> = contaRepositorio.listarAbertas().map { ContaResumoDto.de(it) }

    @Transactional(readOnly = true)
    fun detalhar(contaId: Long): ContaDetalheDto = ContaDetalheDto.de(conta(contaId))

    /** A atendente abre a conta ao entregar o cartão (melhoria M05). */
    @Transactional
    fun abrirConta(numeroComanda: Int): ContaResumoDto {
        val comanda = comandaRepositorio.findByNumero(numeroComanda.toShort())
            ?: throw NaoEncontradoException("Comanda $numeroComanda não existe.")
        if (!comanda.ativa) throw RegraNegocioException("A comanda $numeroComanda está desativada.")
        if (contaRepositorio.buscarAbertaDaComanda(comanda.id!!) != null) {
            throw RegraNegocioException("A comanda $numeroComanda já está aberta.")
        }
        val conta = contaRepositorio.save(Conta(comanda = comanda, abertaEm = OffsetDateTime.now()))
        return ContaResumoDto.de(conta)
    }

    /** Lançamento manual para quem pede no balcão (RF06). */
    @Transactional
    fun lancarManual(contaId: Long, itens: List<ItemReq>, login: String): ContaDetalheDto {
        val conta = conta(contaId)
        pedidoServico.criar(conta, itens, OrigemPedido.ATENDENTE, usuario(login))
        return ContaDetalheDto.de(conta)
    }

    /** Marca (ou desmarca) um item como entregue (RF05). */
    @Transactional
    fun marcarEntregue(itemId: Long, entregue: Boolean): ContaDetalheDto {
        val item = item(itemId)
        val conta = item.pedido.conta
        if (!conta.estaAberta()) throw RegraNegocioException("A conta já foi fechada.")
        if (item.cancelado) throw RegraNegocioException("Este item foi cancelado.")
        item.entregue = entregue
        return ContaDetalheDto.de(conta)
    }

    /** Cancela um item lançado por engano; ele sai do total (melhoria M10). */
    @Transactional
    fun cancelarItem(itemId: Long, login: String): ContaDetalheDto {
        val item = item(itemId)
        val conta = item.pedido.conta
        if (!conta.estaAberta()) throw RegraNegocioException("A conta já foi fechada.")
        if (!item.cancelado) {
            item.cancelado = true
            item.canceladoPor = usuario(login)
            item.canceladoEm = OffsetDateTime.now()
        }
        return ContaDetalheDto.de(conta)
    }

    /** Fecha a conta com o total calculado e libera o cartão (RF07 e RF08). */
    @Transactional
    fun fecharConta(contaId: Long, login: String): FechamentoDto {
        val conta = conta(contaId)
        if (!conta.estaAberta()) throw RegraNegocioException("A conta já foi fechada.")
        val total = conta.total()
        val agora = OffsetDateTime.now()
        conta.totalFechamento = total
        conta.fechadaEm = agora
        conta.fechadaPor = usuario(login)
        return FechamentoDto(conta.id!!, conta.comanda.numero.toInt(), total, conta.itensValidos().size, agora)
    }

    @Transactional(readOnly = true)
    fun cartoes(): List<CartaoDto> =
        comandaRepositorio.listarOrdenadas().map { c -> CartaoDto.de(c, contaRepositorio.buscarAbertaDaComanda(c.id!!)?.id) }

    /** Cartão perdido: gera um novo QR Code e invalida o antigo (melhoria M11). */
    @Transactional
    fun gerarNovoCodigo(comandaId: Long): CartaoDto {
        val comanda = comandaRepositorio.findById(comandaId)
            .orElseThrow { NaoEncontradoException("Comanda $comandaId não existe.") }
        if (contaRepositorio.buscarAbertaDaComanda(comandaId) != null) {
            throw RegraNegocioException("Feche a conta da comanda ${comanda.numero} antes de gerar um novo QR Code.")
        }
        comanda.codigoQr = UUID.randomUUID()
        return CartaoDto.de(comanda, null)
    }
}

/** Cadastro do cardápio pela sócia (RF10). */
@Service
class CardapioServico(
    private val produtoRepositorio: ProdutoRepositorio,
    private val categoriaRepositorio: CategoriaRepositorio,
) {
    @Transactional(readOnly = true)
    fun produtos(): List<ProdutoDto> = produtoRepositorio.listarTodos().map { ProdutoDto.de(it) }

    @Transactional(readOnly = true)
    fun categorias(): List<CategoriaDto> =
        categoriaRepositorio.listarOrdenadas().map { CategoriaDto(it.id!!, it.nome, it.ordem.toInt()) }

    private fun categoria(id: Long): Categoria =
        categoriaRepositorio.findById(id).orElseThrow { NaoEncontradoException("Categoria $id não encontrada.") }

    @Transactional
    fun criarCategoria(req: CategoriaReq): CategoriaDto {
        val c = categoriaRepositorio.save(Categoria(nome = req.nome.trim(), ordem = req.ordem.toShort()))
        return CategoriaDto(c.id!!, c.nome, c.ordem.toInt())
    }

    @Transactional
    fun criarProduto(req: ProdutoReq): ProdutoDto {
        val p = Produto(
            categoria = categoria(req.categoriaId!!),
            nome = req.nome.trim(),
            descricao = req.descricao?.trim()?.ifBlank { null },
            preco = req.preco!!,
        )
        return ProdutoDto.de(produtoRepositorio.save(p))
    }

    @Transactional
    fun atualizarProduto(id: Long, req: ProdutoReq): ProdutoDto {
        val p = produtoRepositorio.findById(id).orElseThrow { NaoEncontradoException("Produto $id não encontrado.") }
        p.categoria = categoria(req.categoriaId!!)
        p.nome = req.nome.trim()
        p.descricao = req.descricao?.trim()?.ifBlank { null }
        p.preco = req.preco!!
        return ProdutoDto.de(p)
    }

    /** Desativar tira o produto do cardápio sem apagar o histórico (ex.: espetinho acabou). */
    @Transactional
    fun alterarAtivo(id: Long, ativo: Boolean): ProdutoDto {
        val p = produtoRepositorio.findById(id).orElseThrow { NaoEncontradoException("Produto $id não encontrado.") }
        p.ativo = ativo
        return ProdutoDto.de(p)
    }
}
