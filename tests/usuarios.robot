*** Settings ***
Documentation     Cadastro, consulta, alteração e exclusão de usuários.
Resource          ../resources/api.resource
Suite Setup       Abrir Sessao
Test Setup        Criar Usuario Do Teste
Test Teardown     Apagar Usuario    ${USUARIO}


*** Test Cases ***
Usuario Cadastrado Pode Ser Consultado
    ${resposta}=    GET On Session    api    /usuarios/${USUARIO}[_id]    expected_status=200
    Dictionaries Should Be Equal    ${resposta.json()}    ${USUARIO}

Email Repetido E Recusado
    ${outro}=    Montar Usuario
    Set To Dictionary    ${outro}    email=${USUARIO}[email]
    ${resposta}=    POST On Session    api    /usuarios    json=${outro}    expected_status=400
    Mensagem Deve Ser    ${resposta}    Este email já está sendo usado

Cadastro Vazio Lista Todos Os Campos Obrigatorios
    ${vazio}=    Create Dictionary
    ${resposta}=    POST On Session    api    /usuarios    json=${vazio}    expected_status=400
    FOR    ${campo}    IN    nome    email    password    administrador
        Should Be Equal    ${resposta.json()}[${campo}]    ${campo} é obrigatório
    END

Email Invalido E Recusado
    ${invalido}=    Montar Usuario
    Set To Dictionary    ${invalido}    email=isso-nao-e-email
    ${resposta}=    POST On Session    api    /usuarios    json=${invalido}    expected_status=400
    Should Be Equal    ${resposta.json()}[email]    email deve ser um email válido

Alteracao De Nome Fica Gravada
    ${dados}=    Create Dictionary
    ...    nome=Nome Alterado
    ...    email=${USUARIO}[email]
    ...    password=${USUARIO}[password]
    ...    administrador=${USUARIO}[administrador]
    PUT On Session    api    /usuarios/${USUARIO}[_id]    json=${dados}    expected_status=200
    ${resposta}=    GET On Session    api    /usuarios/${USUARIO}[_id]    expected_status=200
    Should Be Equal    ${resposta.json()}[nome]    Nome Alterado

Usuario Excluido Nao E Mais Encontrado
    Apagar Usuario    ${USUARIO}
    ${resposta}=    GET On Session    api    /usuarios/${USUARIO}[_id]    expected_status=400
    Mensagem Deve Ser    ${resposta}    Usuário não encontrado


*** Keywords ***
Criar Usuario Do Teste
    ${usuario}=    Cadastrar Usuario
    VAR    ${USUARIO}    ${usuario}    scope=TEST
