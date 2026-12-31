*** Settings ***
Documentation     Entrar com dados certos, errados e incompletos.
Resource          ../resources/api.resource
Suite Setup       Preparar
Suite Teardown    Apagar Usuario    ${USUARIO}


*** Test Cases ***
Login Com Dados Certos Devolve Autorizacao
    ${dados}=    Create Dictionary    email=${USUARIO}[email]    password=${USUARIO}[password]
    ${resposta}=    POST On Session    api    /login    json=${dados}    expected_status=200
    Mensagem Deve Ser    ${resposta}    Login realizado com sucesso
    Should Start With    ${resposta.json()}[authorization]    Bearer${SPACE}

Login Com Senha Errada E Recusado
    ${dados}=    Create Dictionary    email=${USUARIO}[email]    password=outra-senha
    ${resposta}=    POST On Session    api    /login    json=${dados}    expected_status=401
    Mensagem Deve Ser    ${resposta}    Email e/ou senha inválidos
    Dictionary Should Not Contain Key    ${resposta.json()}    authorization

Login Sem Senha Avisa Qual Campo Falta
    ${dados}=    Create Dictionary    email=${USUARIO}[email]
    ${resposta}=    POST On Session    api    /login    json=${dados}    expected_status=400
    Should Be Equal    ${resposta.json()}[password]    password é obrigatório


*** Keywords ***
Preparar
    Abrir Sessao
    ${usuario}=    Cadastrar Usuario
    VAR    ${USUARIO}    ${usuario}    scope=SUITE
