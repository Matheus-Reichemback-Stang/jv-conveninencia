package br.com.jvconveniencia.comandas.repositorio

import br.com.jvconveniencia.comandas.dominio.Categoria
import br.com.jvconveniencia.comandas.dominio.Comanda
import br.com.jvconveniencia.comandas.dominio.Conta
import br.com.jvconveniencia.comandas.dominio.ItemPedido
import br.com.jvconveniencia.comandas.dominio.Pedido
import br.com.jvconveniencia.comandas.dominio.Produto
import br.com.jvconveniencia.comandas.dominio.Usuario
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Query
import org.springframework.data.repository.query.Param
import java.util.UUID

interface UsuarioRepositorio : JpaRepository<Usuario, Long> {
    fun findByLogin(login: String): Usuario?
}

interface CategoriaRepositorio : JpaRepository<Categoria, Long> {
    @Query("select c from Categoria c order by c.ordem, c.nome")
    fun listarOrdenadas(): List<Categoria>
}

interface ProdutoRepositorio : JpaRepository<Produto, Long> {
    @Query("select p from Produto p join fetch p.categoria c where p.ativo = true order by c.ordem, p.nome")
    fun listarAtivos(): List<Produto>

    @Query("select p from Produto p join fetch p.categoria c order by c.ordem, p.nome")
    fun listarTodos(): List<Produto>
}

interface ComandaRepositorio : JpaRepository<Comanda, Long> {
    fun findByCodigoQr(codigoQr: UUID): Comanda?

    fun findByNumero(numero: Short): Comanda?

    @Query("select c from Comanda c order by c.numero")
    fun listarOrdenadas(): List<Comanda>
}

interface ContaRepositorio : JpaRepository<Conta, Long> {
    @Query("select c from Conta c where c.comanda.id = :comandaId and c.fechadaEm is null")
    fun buscarAbertaDaComanda(@Param("comandaId") comandaId: Long): Conta?

    @Query("select c from Conta c where c.fechadaEm is null order by c.abertaEm")
    fun listarAbertas(): List<Conta>
}

interface PedidoRepositorio : JpaRepository<Pedido, Long>

interface ItemPedidoRepositorio : JpaRepository<ItemPedido, Long>
