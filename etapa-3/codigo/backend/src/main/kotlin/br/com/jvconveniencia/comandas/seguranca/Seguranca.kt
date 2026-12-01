package br.com.jvconveniencia.comandas.seguranca

import br.com.jvconveniencia.comandas.dominio.Usuario
import br.com.jvconveniencia.comandas.repositorio.UsuarioRepositorio
import br.com.jvconveniencia.comandas.servico.CredenciaisInvalidasException
import br.com.jvconveniencia.comandas.web.TokenDto
import com.nimbusds.jose.jwk.source.ImmutableSecret
import com.nimbusds.jose.proc.SecurityContext
import org.slf4j.LoggerFactory
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.CommandLineRunner
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.http.HttpMethod
import org.springframework.security.config.Customizer
import org.springframework.security.config.annotation.web.builders.HttpSecurity
import org.springframework.security.config.http.SessionCreationPolicy
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder
import org.springframework.security.crypto.password.PasswordEncoder
import org.springframework.security.oauth2.jose.jws.MacAlgorithm
import org.springframework.security.oauth2.jwt.JwsHeader
import org.springframework.security.oauth2.jwt.JwtClaimsSet
import org.springframework.security.oauth2.jwt.JwtDecoder
import org.springframework.security.oauth2.jwt.JwtEncoder
import org.springframework.security.oauth2.jwt.JwtEncoderParameters
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder
import org.springframework.security.web.SecurityFilterChain
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import org.springframework.web.cors.CorsConfiguration
import org.springframework.web.cors.CorsConfigurationSource
import org.springframework.web.cors.UrlBasedCorsConfigurationSource
import java.time.Instant
import java.time.temporal.ChronoUnit
import javax.crypto.SecretKey
import javax.crypto.spec.SecretKeySpec

@Configuration
class SegurancaConfig {

    /** Rotas públicas: cardápio pelo QR Code e login. O painel exige token. */
    @Bean
    fun filtroSeguranca(http: HttpSecurity): SecurityFilterChain {
        http
            .csrf { it.disable() }
            .cors(Customizer.withDefaults())
            .sessionManagement { it.sessionCreationPolicy(SessionCreationPolicy.STATELESS) }
            .authorizeHttpRequests {
                it.requestMatchers(HttpMethod.OPTIONS, "/**").permitAll()
                    .requestMatchers("/api/publico/**", "/api/auth/**").permitAll()
                    .requestMatchers("/api/painel/**").authenticated()
                    .anyRequest().permitAll()
            }
            .oauth2ResourceServer { it.jwt(Customizer.withDefaults()) }
        return http.build()
    }

    @Bean
    fun chaveJwt(@Value("\${app.jwt.segredo}") segredo: String): SecretKey {
        require(segredo.toByteArray().size >= 32) { "app.jwt.segredo precisa ter pelo menos 32 caracteres." }
        return SecretKeySpec(segredo.toByteArray(), "HmacSHA256")
    }

    @Bean
    fun jwtDecoder(chaveJwt: SecretKey): JwtDecoder =
        NimbusJwtDecoder.withSecretKey(chaveJwt).macAlgorithm(MacAlgorithm.HS256).build()

    @Bean
    fun jwtEncoder(chaveJwt: SecretKey): JwtEncoder = NimbusJwtEncoder(ImmutableSecret<SecurityContext>(chaveJwt))

    @Bean
    fun passwordEncoder(): PasswordEncoder = BCryptPasswordEncoder()

    @Bean
    fun corsConfigurationSource(@Value("\${app.cors.origens}") origens: List<String>): CorsConfigurationSource {
        val config = CorsConfiguration()
        config.setAllowedOriginPatterns(origens.map { it.trim() })
        config.setAllowedMethods(listOf("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"))
        config.setAllowedHeaders(listOf("*"))
        val fonte = UrlBasedCorsConfigurationSource()
        fonte.registerCorsConfiguration("/api/**", config)
        return fonte
    }

    /** Cria o primeiro usuário do painel se o banco estiver vazio. */
    @Bean
    fun criarPrimeiroUsuario(
        usuarios: UsuarioRepositorio,
        encoder: PasswordEncoder,
        @Value("\${app.admin.nome}") nome: String,
        @Value("\${app.admin.login}") login: String,
        @Value("\${app.admin.senha}") senha: String,
    ) = CommandLineRunner {
        if (usuarios.count() == 0L) {
            usuarios.save(Usuario(nome = nome, login = login, senhaHash = encoder.encode(senha)))
            val log = LoggerFactory.getLogger(SegurancaConfig::class.java)
            log.warn("Usuário inicial '{}' criado. Troque a senha padrão definindo APP_ADMIN_SENHA.", login)
        }
    }
}

@Service
class AutenticacaoServico(
    private val usuarios: UsuarioRepositorio,
    private val encoder: PasswordEncoder,
    private val jwtEncoder: JwtEncoder,
) {
    @Transactional(readOnly = true)
    fun entrar(login: String, senha: String): TokenDto {
        val usuario = usuarios.findByLogin(login.trim())
        if (usuario == null || !usuario.ativo || !encoder.matches(senha, usuario.senhaHash)) {
            throw CredenciaisInvalidasException()
        }
        val agora = Instant.now()
        val claims = JwtClaimsSet.builder()
            .issuer("jv-comandas")
            .issuedAt(agora)
            .expiresAt(agora.plus(12, ChronoUnit.HOURS))
            .subject(usuario.login)
            .claim("nome", usuario.nome)
            .build()
        val cabecalho = JwsHeader.with(MacAlgorithm.HS256).build()
        val token = jwtEncoder.encode(JwtEncoderParameters.from(cabecalho, claims)).tokenValue
        return TokenDto(token, usuario.nome)
    }
}
