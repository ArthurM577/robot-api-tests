*** Settings ***
Documentation     Quem pode cadastrar produto e quais dados são aceitos.
Resource          ../resources/api.resource
Suite Setup       Preparar
Suite Teardown    Limpar


*** Test Cases ***
Administrador Cadastra Produto
    ${produto}=    Cadastrar Produto    ${ADMIN_AUTORIZADO}
    ${resposta}=    GET On Session    api    /produtos/${produto}[_id]    expected_status=200
    Dictionaries Should Be Equal    ${resposta.json()}    ${produto}
    [Teardown]    Apagar Produto    ${produto}    ${ADMIN_AUTORIZADO}

Sem Login Nao Cadastra Produto
    ${produto}=    Montar Produto
    ${resposta}=    POST On Session    api    /produtos    json=${produto}    expected_status=401
    Mensagem Deve Ser    ${resposta}
    ...    Token de acesso ausente, inválido, expirado ou usuário do token não existe mais

Usuario Comum Nao Cadastra Produto
    ${produto}=    Montar Produto
    ${resposta}=    POST On Session    api    /produtos    json=${produto}    headers=${COMUM_AUTORIZADO}
    ...    expected_status=403
    Mensagem Deve Ser    ${resposta}    Rota exclusiva para administradores

Preco Zero E Estoque Negativo Sao Recusados
    ${produto}=    Montar Produto    preco=${0}    quantidade=${-1}
    ${resposta}=    POST On Session    api    /produtos    json=${produto}    headers=${ADMIN_AUTORIZADO}
    ...    expected_status=400
    Should Be Equal    ${resposta.json()}[preco]    preco deve ser um número positivo
    Should Be Equal    ${resposta.json()}[quantidade]    quantidade deve ser maior ou igual a 0

Nome De Produto Repetido E Recusado
    ${produto}=    Cadastrar Produto    ${ADMIN_AUTORIZADO}
    ${repetido}=    Montar Produto
    Set To Dictionary    ${repetido}    nome=${produto}[nome]
    ${resposta}=    POST On Session    api    /produtos    json=${repetido}    headers=${ADMIN_AUTORIZADO}
    ...    expected_status=400
    Mensagem Deve Ser    ${resposta}    Já existe produto com esse nome
    [Teardown]    Apagar Produto    ${produto}    ${ADMIN_AUTORIZADO}


*** Keywords ***
Preparar
    Abrir Sessao
    ${admin}=    Cadastrar Usuario    administrador=true
    ${comum}=    Cadastrar Usuario
    ${admin_autorizado}=    Entrar    ${admin}
    ${comum_autorizado}=    Entrar    ${comum}
    VAR    ${ADMIN}    ${admin}    scope=SUITE
    VAR    ${COMUM}    ${comum}    scope=SUITE
    VAR    ${ADMIN_AUTORIZADO}    ${admin_autorizado}    scope=SUITE
    VAR    ${COMUM_AUTORIZADO}    ${comum_autorizado}    scope=SUITE

Limpar
    Apagar Usuario    ${ADMIN}
    Apagar Usuario    ${COMUM}
