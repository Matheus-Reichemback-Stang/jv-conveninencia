package br.com.jvconveniencia.comandas.web

import br.com.jvconveniencia.comandas.seguranca.AutenticacaoServico
import br.com.jvconveniencia.comandas.servico.CardapioServico
import br.com.jvconveniencia.comandas.servico.ClienteServico
import br.com.jvconveniencia.comandas.servico.CredenciaisInvalidasException
import br.com.jvconveniencia.comandas.servico.NaoEncontradoException
import br.com.jvconveniencia.comandas.servico.PainelServico
import br.com.jvconveniencia.comandas.servico.RegraNegocioException
import jakarta.validation.Valid
import org.springframework.http.HttpStatus
import org.springframework.http.converter.HttpMessageNotReadableException
import org.springframework.security.core.annotation.AuthenticationPrincipal
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.web.bind.MethodArgumentNotValidException
import org.springframework.web.bind.annotation.ExceptionHandler
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PatchMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController
import org.springframework.web.bind.annotation.RestControllerAdvice
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException
import java.util.UUID

@RestController
@RequestMapping("/api/auth")
class AuthControlador(private val autenticacao: AutenticacaoServico) {
    @PostMapping("/login")
    fun login(@Valid @RequestBody req: LoginReq): TokenDto = autenticacao.entrar(req.login, req.senha)
}

/** Rotas abertas, usadas pelo cliente que leu o QR Code do cartão. */
@RestController
@RequestMapping("/api/publico/comandas/{codigo}")
class ClienteControlador(private val cliente: ClienteServico) {
    @GetMapping
    fun cardapio(@PathVariable codigo: UUID): ComandaPublicaDto = cliente.abrirCardapio(codigo)

    @PostMapping("/pedidos")
    @ResponseStatus(HttpStatus.CREATED)
    fun pedir(@PathVariable codigo: UUID, @Valid @RequestBody req: NovoPedidoReq): ContaDetalheDto =
        cliente.fazerPedido(codigo, req.itens)

    @GetMapping("/pedidos")
    fun meusPedidos(@PathVariable codigo: UUID): ContaDetalheDto = cliente.meusPedidos(codigo)
}

/** Painel da sócia: exige login. */
@RestController
@RequestMapping("/api/painel")
class PainelControlador(private val painel: PainelServico) {

    @GetMapping("/contas")
    fun contasAbertas(): List<ContaResumoDto> = painel.contasAbertas()

    @GetMapping("/contas/{id}")
    fun conta(@PathVariable id: Long): ContaDetalheDto = painel.detalhar(id)

    @PostMapping("/comandas/{numero}/abrir")
    @ResponseStatus(HttpStatus.CREATED)
    fun abrir(@PathVariable numero: Int): ContaResumoDto = painel.abrirConta(numero)

    @PostMapping("/contas/{id}/pedidos")
    @ResponseStatus(HttpStatus.CREATED)
    fun lancar(
        @PathVariable id: Long,
        @Valid @RequestBody req: NovoPedidoReq,
        @AuthenticationPrincipal jwt: Jwt,
    ): ContaDetalheDto = painel.lancarManual(id, req.itens, jwt.subject)

    @PatchMapping("/itens/{id}/entregue")
    fun entregue(@PathVariable id: Long, @RequestBody req: EntregueReq): ContaDetalheDto =
        painel.marcarEntregue(id, req.entregue)

    @PatchMapping("/itens/{id}/cancelar")
    fun cancelar(@PathVariable id: Long, @AuthenticationPrincipal jwt: Jwt): ContaDetalheDto =
        painel.cancelarItem(id, jwt.subject)

    @PostMapping("/contas/{id}/fechar")
    fun fechar(@PathVariable id: Long, @AuthenticationPrincipal jwt: Jwt): FechamentoDto =
        painel.fecharConta(id, jwt.subject)

    @GetMapping("/comandas")
    fun cartoes(): List<CartaoDto> = painel.cartoes()

    @PostMapping("/comandas/{id}/novo-codigo")
    fun novoCodigo(@PathVariable id: Long): CartaoDto = painel.gerarNovoCodigo(id)
}

@RestController
@RequestMapping("/api/painel")
class CardapioControlador(private val cardapio: CardapioServico) {
    @GetMapping("/produtos")
    fun produtos(): List<ProdutoDto> = cardapio.produtos()

    @PostMapping("/produtos")
    @ResponseStatus(HttpStatus.CREATED)
    fun criar(@Valid @RequestBody req: ProdutoReq): ProdutoDto = cardapio.criarProduto(req)

    @PutMapping("/produtos/{id}")
    fun atualizar(@PathVariable id: Long, @Valid @RequestBody req: ProdutoReq): ProdutoDto =
        cardapio.atualizarProduto(id, req)

    @PatchMapping("/produtos/{id}/ativo")
    fun ativo(@PathVariable id: Long, @RequestBody req: AtivoReq): ProdutoDto = cardapio.alterarAtivo(id, req.ativo)

    @GetMapping("/categorias")
    fun categorias(): List<CategoriaDto> = cardapio.categorias()

    @PostMapping("/categorias")
    @ResponseStatus(HttpStatus.CREATED)
    fun criarCategoria(@Valid @RequestBody req: CategoriaReq): CategoriaDto = cardapio.criarCategoria(req)
}

data class ErroDto(val mensagem: String)

/** Converte as exceções em respostas com mensagem em português, que o app mostra na tela. */
@RestControllerAdvice
class TratadorDeErros {
    @ExceptionHandler(NaoEncontradoException::class)
    @ResponseStatus(HttpStatus.NOT_FOUND)
    fun naoEncontrado(e: NaoEncontradoException) = ErroDto(e.message ?: "Não encontrado.")

    @ExceptionHandler(RegraNegocioException::class)
    @ResponseStatus(HttpStatus.CONFLICT)
    fun regra(e: RegraNegocioException) = ErroDto(e.message ?: "Operação não permitida.")

    @ExceptionHandler(CredenciaisInvalidasException::class)
    @ResponseStatus(HttpStatus.UNAUTHORIZED)
    fun credenciais(e: CredenciaisInvalidasException) = ErroDto(e.message ?: "Login ou senha inválidos.")

    @ExceptionHandler(MethodArgumentNotValidException::class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    fun validacao(e: MethodArgumentNotValidException): ErroDto {
        val primeiro = e.bindingResult.fieldErrors.firstOrNull()
        return ErroDto(primeiro?.let { "${it.field}: ${it.defaultMessage}" } ?: "Dados inválidos.")
    }

    @ExceptionHandler(HttpMessageNotReadableException::class, MethodArgumentTypeMismatchException::class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    fun requisicaoInvalida(e: Exception) = ErroDto("Requisição inválida.")
}
