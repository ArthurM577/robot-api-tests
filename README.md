# robot-api-tests

Testes automáticos de uma API de loja virtual, escritos com Robot Framework. A API testada é a [ServeRest](https://github.com/ServeRest/ServeRest), um projeto brasileiro de código aberto feito para treinar testes.

![Relatório do Robot Framework com os 19 testes aprovados](docs/relatorio.png)

*Relatório gerado pelo próprio Robot Framework em 31/12/2026.*

## Como usar

Precisa de Python 3.10 ou mais novo.

```bash
git clone https://github.com/ArthurM577/robot-api-tests
cd robot-api-tests
pip install -r requirements.txt
robot -d resultados tests
```

Abra `resultados/report.html` para ver o relatório. Sem mais nada, os testes usam o endereço público `https://serverest.dev`.

Para testar em uma cópia só sua, com Docker:

```bash
docker run -d -p 3000:3000 paulogoncalvesbh/serverest:3.8.0
robot -d resultados -v URL:http://localhost:3000 tests
```

## O que é testado

| Arquivo | Testes | O que confere |
|---|---|---|
| `login.robot` | 3 | Entrar com dados certos, errados e incompletos |
| `usuarios.robot` | 6 | Cadastro, e-mail repetido, campos obrigatórios, alteração e exclusão |
| `produtos.robot` | 5 | Só administrador cadastra; preço, estoque e nome repetido |
| `carrinhos.robot` | 5 | O estoque desce na compra, volta no cancelamento e nunca passa do limite |

Exemplo de um teste:

```robotframework
Nao Vende Mais Do Que Tem
    ${carrinho}=    Montar Carrinho    ${PRODUTO}[_id]    ${6}
    ${resposta}=    POST On Session    api    /carrinhos    json=${carrinho}    headers=${AUTORIZADO}
    ...    expected_status=400
    Mensagem Deve Ser    ${resposta}    Produto não possui quantidade suficiente
    Estoque Deve Ser    ${PRODUTO}[_id]    5
```

## Escolhas

- **Cada teste cria os próprios dados.** Nenhum depende de outro nem do que já existe na API.
- **Tudo é apagado no fim, mesmo quando o teste falha.** A ordem importa: a API não deixa apagar produto nem usuário com carrinho aberto.
- **Confere o efeito, não só a resposta.** Depois de uma compra recusada, o teste consulta o estoque de novo.
- **No GitHub, a API roda dentro da própria verificação.** Assim um problema no site público não derruba os testes. O relatório fica guardado em cada execução.

---

Projeto de estudo, escrito com um agente de IA. Licença MIT.
