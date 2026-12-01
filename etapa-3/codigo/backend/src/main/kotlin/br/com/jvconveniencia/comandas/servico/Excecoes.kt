package br.com.jvconveniencia.comandas.servico

/** Recurso que não existe (responde 404). */
class NaoEncontradoException(mensagem: String) : RuntimeException(mensagem)

/** Ação que quebra uma regra da operação, ex.: pedir em comanda fechada (responde 409). */
class RegraNegocioException(mensagem: String) : RuntimeException(mensagem)

/** Login ou senha inválidos (responde 401). */
class CredenciaisInvalidasException : RuntimeException("Login ou senha inválidos.")
