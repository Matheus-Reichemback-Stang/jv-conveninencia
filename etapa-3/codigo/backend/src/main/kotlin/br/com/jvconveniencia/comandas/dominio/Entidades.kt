package br.com.jvconveniencia.comandas.dominio

import jakarta.persistence.CascadeType
import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.EnumType
import jakarta.persistence.Enumerated
import jakarta.persistence.FetchType
import jakarta.persistence.GeneratedValue
import jakarta.persistence.GenerationType
import jakarta.persistence.Id
import jakarta.persistence.JoinColumn
import jakarta.persistence.ManyToOne
import jakarta.persistence.OneToMany
import jakarta.persistence.OrderBy
import jakarta.persistence.Table
import java.math.BigDecimal
import java.time.OffsetDateTime
import java.util.UUID

/** Sócia ou atendente que acessa o painel. */
@Entity
@Table(name = "usuario")
class Usuario(
    @Column(nullable = false) var nome: String,
    @Column(nullable = false, unique = true) var login: String,
    @Column(name = "senha_hash", nullable = false) var senhaHash: String,
    @Column(nullable = false) var ativo: Boolean = true,
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) var id: Long? = null,
)

@Entity
@Table(name = "categoria")
class Categoria(
    @Column(nullable = false) var nome: String,
    @Column(nullable = false) var ordem: Short = 0,
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) var id: Long? = null,
)

@Entity
@Table(name = "produto")
class Produto(
    @ManyToOne(fetch = FetchType.EAGER, optional = false)
    @JoinColumn(name = "categoria_id", nullable = false)
    var categoria: Categoria,
    @Column(nullable = false) var nome: String,
    var descricao: String? = null,
    @Column(nullable = false) var preco: BigDecimal,
    @Column(nullable = false) var ativo: Boolean = true,
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) var id: Long? = null,
)

/** Cartão físico. O QR Code leva o código aleatório, nunca só o número. */
@Entity
@Table(name = "comanda")
class Comanda(
    @Column(nullable = false, unique = true) var numero: Short,
    @Column(name = "codigo_qr", nullable = false, unique = true) var codigoQr: UUID,
    @Column(nullable = false) var ativa: Boolean = true,
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) var id: Long? = null,
)

/** Visita de um cliente com um cartão: aberta pela atendente, encerrada no fechamento. */
@Entity
@Table(name = "conta")
class Conta(
    @ManyToOne(fetch = FetchType.EAGER, optional = false)
    @JoinColumn(name = "comanda_id", nullable = false)
    var comanda: Comanda,
    @Column(name = "aberta_em", nullable = false) var abertaEm: OffsetDateTime,
    @Column(name = "fechada_em") var fechadaEm: OffsetDateTime? = null,
    @Column(name = "total_fechamento") var totalFechamento: BigDecimal? = null,
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "fechada_por_id")
    var fechadaPor: Usuario? = null,
    @OneToMany(mappedBy = "conta", cascade = [CascadeType.ALL])
    @OrderBy("criadoEm ASC")
    var pedidos: MutableList<Pedido> = mutableListOf(),
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) var id: Long? = null,
) {
    fun estaAberta(): Boolean = fechadaEm == null

    /** Itens que contam na conta (os cancelados ficam de fora). */
    fun itensValidos(): List<ItemPedido> = pedidos.flatMap { it.itens }.filter { !it.cancelado }

    fun total(): BigDecimal = itensValidos().fold(BigDecimal.ZERO) { soma, item -> soma.add(item.subtotal()) }

    fun itensPendentes(): Int = itensValidos().count { !it.entregue }
}

enum class OrigemPedido { CLIENTE, ATENDENTE }

@Entity
@Table(name = "pedido")
class Pedido(
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "conta_id", nullable = false)
    var conta: Conta,
    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 10)
    var origem: OrigemPedido,
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "usuario_id")
    var usuario: Usuario? = null,
    @Column(name = "criado_em", nullable = false) var criadoEm: OffsetDateTime,
    @OneToMany(mappedBy = "pedido", cascade = [CascadeType.ALL], orphanRemoval = true)
    var itens: MutableList<ItemPedido> = mutableListOf(),
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) var id: Long? = null,
)

@Entity
@Table(name = "item_pedido")
class ItemPedido(
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "pedido_id", nullable = false)
    var pedido: Pedido,
    @ManyToOne(fetch = FetchType.EAGER, optional = false)
    @JoinColumn(name = "produto_id", nullable = false)
    var produto: Produto,
    @Column(nullable = false) var quantidade: Short,
    @Column(name = "preco_unitario", nullable = false) var precoUnitario: BigDecimal,
    @Column(nullable = false) var entregue: Boolean = false,
    @Column(nullable = false) var cancelado: Boolean = false,
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "cancelado_por_id")
    var canceladoPor: Usuario? = null,
    @Column(name = "cancelado_em") var canceladoEm: OffsetDateTime? = null,
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) var id: Long? = null,
) {
    fun subtotal(): BigDecimal = precoUnitario.multiply(BigDecimal.valueOf(quantidade.toLong()))
}
