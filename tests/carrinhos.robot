*** Settings ***
Documentation     Regras da compra: o estoque desce, volta e nunca fica negativo.
Resource          ../resources/api.resource
Suite Setup       Abrir Sessao
Test Setup        Preparar Loja
Test Teardown     Limpar Loja


*** Test Cases ***
Carrinho Reserva O Estoque E Cancelar Devolve
    Colocar No Carrinho    2
    Estoque Deve Ser    ${PRODUTO}[_id]    3
    ${resposta}=    DELETE On Session    api    /carrinhos/cancelar-compra    headers=${AUTORIZADO}
    ...    expected_status=200
    Mensagem Deve Ser    ${resposta}    Registro excluído com sucesso. Estoque dos produtos reabastecido
    Estoque Deve Ser    ${PRODUTO}[_id]    5

Compra Concluida Baixa O Estoque De Vez
    Colocar No Carrinho    2
    DELETE On Session    api    /carrinhos/concluir-compra    headers=${AUTORIZADO}    expected_status=200
    Estoque Deve Ser    ${PRODUTO}[_id]    3

Nao Vende Mais Do Que Tem
    ${carrinho}=    Montar Carrinho    ${PRODUTO}[_id]    ${6}
    ${resposta}=    POST On Session    api    /carrinhos    json=${carrinho}    headers=${AUTORIZADO}
    ...    expected_status=400
    Mensagem Deve Ser    ${resposta}    Produto não possui quantidade suficiente
    Estoque Deve Ser    ${PRODUTO}[_id]    5

Cada Pessoa Tem So Um Carrinho
    Colocar No Carrinho    1
    ${carrinho}=    Montar Carrinho    ${PRODUTO}[_id]    ${1}
    ${resposta}=    POST On Session    api    /carrinhos    json=${carrinho}    headers=${AUTORIZADO}
    ...    expected_status=400
    Mensagem Deve Ser    ${resposta}    Não é permitido ter mais de 1 carrinho
    Estoque Deve Ser    ${PRODUTO}[_id]    4

Produto Em Carrinho Nao Pode Ser Excluido
    Colocar No Carrinho    1
    ${resposta}=    DELETE On Session    api    /produtos/${PRODUTO}[_id]    headers=${AUTORIZADO}
    ...    expected_status=400
    Mensagem Deve Ser    ${resposta}    Não é permitido excluir produto que faz parte de carrinho


*** Keywords ***
Preparar Loja
    ${admin}=    Cadastrar Usuario    administrador=true
    ${autorizado}=    Entrar    ${admin}
    ${produto}=    Cadastrar Produto    ${autorizado}    quantidade=${5}
    VAR    ${ADMIN}    ${admin}    scope=TEST
    VAR    ${AUTORIZADO}    ${autorizado}    scope=TEST
    VAR    ${PRODUTO}    ${produto}    scope=TEST

Colocar No Carrinho
    [Arguments]    ${quantidade}
    ${quantidade}=    Convert To Integer    ${quantidade}
    ${carrinho}=    Montar Carrinho    ${PRODUTO}[_id]    ${quantidade}
    POST On Session    api    /carrinhos    json=${carrinho}    headers=${AUTORIZADO}    expected_status=201

Limpar Loja
    [Documentation]    A ordem importa: a API não deixa apagar produto nem usuário com carrinho aberto.
    DELETE On Session    api    /carrinhos/cancelar-compra    headers=${AUTORIZADO}    expected_status=200
    Apagar Produto    ${PRODUTO}    ${AUTORIZADO}
    Apagar Usuario    ${ADMIN}
