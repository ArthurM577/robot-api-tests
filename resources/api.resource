*** Settings ***
Documentation     Palavras-chave usadas por todos os testes da API ServeRest.
Library           RequestsLibrary
Library           Collections
Library           String


*** Variables ***
${URL}            https://serverest.dev
${SENHA}          senha-de-teste


*** Keywords ***
Abrir Sessao
    [Documentation]    Abre a conexão com a API. Troque o endereço com: robot -v URL:http://localhost:3000 tests
    Create Session    api    ${URL}    timeout=20    max_retries=2    verify=${True}

Gerar Texto Unico
    [Documentation]    Evita que dois testes usem o mesmo e-mail ou nome de produto.
    ${sufixo}=    Generate Random String    12    [LOWER][NUMBERS]
    RETURN    ${sufixo}

Montar Usuario
    [Arguments]    ${administrador}=false
    ${sufixo}=    Gerar Texto Unico
    ${usuario}=    Create Dictionary
    ...    nome=Pessoa de Teste ${sufixo}
    ...    email=teste.${sufixo}@example.com
    ...    password=${SENHA}
    ...    administrador=${administrador}
    RETURN    ${usuario}

Cadastrar Usuario
    [Documentation]    Cria um usuário e devolve os dados dele, já com o _id.
    [Arguments]    ${administrador}=false
    ${usuario}=    Montar Usuario    ${administrador}
    ${resposta}=    POST On Session    api    /usuarios    json=${usuario}    expected_status=201
    Set To Dictionary    ${usuario}    _id=${resposta.json()}[_id]
    RETURN    ${usuario}

Entrar
    [Documentation]    Faz login e devolve o cabeçalho que autoriza as próximas chamadas.
    [Arguments]    ${usuario}
    ${dados}=    Create Dictionary    email=${usuario}[email]    password=${usuario}[password]
    ${resposta}=    POST On Session    api    /login    json=${dados}    expected_status=200
    ${cabecalho}=    Create Dictionary    Authorization=${resposta.json()}[authorization]
    RETURN    ${cabecalho}

Montar Produto
    [Arguments]    ${preco}=${50}    ${quantidade}=${5}
    ${sufixo}=    Gerar Texto Unico
    ${produto}=    Create Dictionary
    ...    nome=Produto de Teste ${sufixo}
    ...    preco=${preco}
    ...    descricao=Criado por teste automatico
    ...    quantidade=${quantidade}
    RETURN    ${produto}

Cadastrar Produto
    [Arguments]    ${cabecalho}    ${quantidade}=${5}
    ${produto}=    Montar Produto    quantidade=${quantidade}
    ${resposta}=    POST On Session    api    /produtos    json=${produto}    headers=${cabecalho}
    ...    expected_status=201
    Set To Dictionary    ${produto}    _id=${resposta.json()}[_id]
    RETURN    ${produto}

Montar Carrinho
    [Arguments]    ${id_produto}    ${quantidade}
    ${item}=    Create Dictionary    idProduto=${id_produto}    quantidade=${quantidade}
    ${itens}=    Create List    ${item}
    ${carrinho}=    Create Dictionary    produtos=${itens}
    RETURN    ${carrinho}

Estoque Deve Ser
    [Arguments]    ${id_produto}    ${esperado}
    ${resposta}=    GET On Session    api    /produtos/${id_produto}    expected_status=200
    Should Be Equal As Integers    ${resposta.json()}[quantidade]    ${esperado}

Mensagem Deve Ser
    [Arguments]    ${resposta}    ${esperada}
    Should Be Equal    ${resposta.json()}[message]    ${esperada}

Apagar Usuario
    [Arguments]    ${usuario}
    DELETE On Session    api    /usuarios/${usuario}[_id]    expected_status=200

Apagar Produto
    [Arguments]    ${produto}    ${cabecalho}
    DELETE On Session    api    /produtos/${produto}[_id]    headers=${cabecalho}    expected_status=200
