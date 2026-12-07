-- =========================================
-- Semana 1 (02/12) - Conhecendo as tabelas
-- =========================================

-- Explorar cada tabela (trocar o nome após o FROM)

	SELECT *
	FROM campanhas
	LIMIT 10;

	SELECT *
	FROM clientes
	LIMIT 10;

	SELECT *
	FROM contatos_campanha
	LIMIT 10;

	SELECT *
	FROM contratos
	LIMIT 10;

	SELECT *
	FROM parcelas
	LIMIT 10;

	SELECT *
	FROM pagamentos
	LIMIT 10;

-- Mapa de relacionamentos:
-- clientes <- contratos <- parcelas <- pagamentos
-- campanhas <- contatos_campanha -> contratos

-- Quantas parcelas existem?
	SELECT COUNT(*)
	FROM parcelas;

-- Resultado: 19.692 (contratos de 24, 36, 48 ou 60 parcelas)

-- Como queria saber quantos contratos existiam por quantidade de parcela, comecei usando SELECT
-- COUNT(*) FROM parcelas, porém, como parti da exploração inicial, onde limitava a 10 linhas (com o
-- Limit 10), parti de 24 e 36 parcelas. O número fazia sentido, mas estava errado, pois precisava
-- saber quantos totais distintos de parcelas existiam. Usei, então SELECT COUNT(DISTINCT
-- qtd_parcelas) FROM contratos para determinar quantos totais existiam. Em seguida, SELECT
-- DISTINCT qtd_parcelas FROM contratos para saber quais eram esses totais. Assim, parti para SELECT
-- COUNT(DISTINCT id_contrato) FROM contratos WHERE qtd_parcelas para conferir quantos contratos
-- existem para cada total de parcelas. Isso só mostra o risco de se avaliar uma tabela ou coluna a
-- partir de uma amostra pequena.


	SELECT COUNT(DISTINCT qtd_parcelas)
	FROM contratos;
--	4

	SELECT DISTINCT qtd_parcelas
	FROM contratos;
--	24, 36, 48 e 60

	SELECT COUNT(DISTINCT id_contrato)
	FROM contratos
	WHERE qtd_parcelas = 24;
--	118

	SELECT COUNT(DISTINCT id_contrato)
	FROM contratos
	WHERE qtd_parcelas = 36;
--	118

	SELECT COUNT(DISTINCT id_contrato)
	FROM contratos
	WHERE qtd_parcelas = 48;
--	124

	SELECT COUNT(DISTINCT id_contrato)
	FROM contratos
	WHERE qtd_parcelas = 60;
--	111

--	A soma dos contratos por parcela bate com o total de contratos encontrados (111+124+118+118 =
--	471)

-- =========================================
-- Semana 1 (03/12) - Quantos empreendimentos existem de verdade?
-- =========================================

--	Quantos empreendimentos de fato? 4

	SELECT DISTINCT empreendimento
	FROM contratos;
--	Parque das Gralhas, Residencial Aurora, Vila Horizonte, Jardim das Araucárias, Jardim das
--	Araucarias

	SELECT COUNT(DISTINCT empreendimento)
	FROM contratos;
--	5 (Porém, contando Jardim das Araucárias e Jardim das Araucarias como dois empreendimentos
--	diferentes).

	SELECT COUNT(DISTINCT REPLACE (empreendimento, 'Jardim das Araucárias', 'Jardim das Araucarias'))
	FROM contratos;
--	4

--	Aqui o problema foi que existia um empreendimento que aparecia 2 vezes, por uso de acento em uma
--	grafia, e sem acento em outra. Encontrei esse erro usando o SELECT DISTINCT empreendimento FROM
--	contratos. Assim, a contagem de total de empreendimentos aparecia errada, pois, usando SELECT
--	COUNT(DISTINCT empreendimento) FROM contratos mostrava 5 empreendimentos.
--	Tinha usado UPDATE contratos set empreendimento = 'Jardim das Araucarias' WHERE empreendimento =
--	'Jardim das Araucárias'; mas como esse comando altera a base, reverti a alteração. Decidi usar
--	SELECT COUNT(DISTINCT REPLACE (empreendimento, 'Jardim das Araucárias', 'Jardim das
--	Araucarias')) FROM contratos; no lugar, e contou corretamente 4 empreendimentos, sem alterar a
--	base.

-- =========================================
-- Semana 1 (04/12) - Quem são os clientes de Curitiba?
-- =========================================

--	Quem são os clientes de Curitiba?

	SELECT COUNT(DISTINCT cidade)
	FROM clientes;
--	12

	SELECT DISTINCT cidade
	FROM clientes;
--	Ctba, Joinville, Ponta Grossa, Araucária, Pinhais, Curitiba, curitiba , Colombo, São José dos
--	Pinhais, CURITIBA, São Paulo, Florianópolis. Perceber as 4 diferentes grafias de Curitiba.
--	'Ctba' , 'Curitiba', 'curitiba ' e 'CURITIBA'. Ou seja, 12 valores distintos, na verdade,
--	correspondem a 9 cidades de fato.

	SELECT COUNT(*)
	FROM clientes
	WHERE cidade = 'curitiba ';
-- 33

	SELECT COUNT(*)
	FROM clientes
	WHERE cidade = 'CURITIBA';
-- 25

	SELECT COUNT(*)
	FROM clientes
	WHERE cidade = 'Curitiba';
-- 73

	SELECT COUNT(*)
	FROM clientes
	WHERE cidade = 'Ctba';
-- 28

-- Conferência por grafias distintas trouxe que, na verdade, o total de vezes que Curitiba aparece é
-- de 159 vezes, ou seja, 159 clientes de Curitiba.

	SELECT COUNT(*)
	FROM clientes
	WHERE REPLACE(LOWER(TRIM(cidade)), 'ctba', 'curitiba' ) = 'curitiba';
--	159, o total de 'Ctba', 'curitiba ', 'Curitiba' e 'CURITIBA'

	SELECT COUNT(*)
	FROM clientes
	WHERE LOWER(TRIM(cidade)) = 'curitiba'
	OR LOWER(TRIM(cidade)) = 'ctba';
--	159, também, sem tantas transformações, mas sim incluindo novas condições.

--	Algumas observações: Se fizéssemos apenas uma consulta simples, encontraríamos 73 clientes (como
--	apontado no bloco de grafias acima), e não os 159 do total. Isso representaria 86 clientes não
--	reconhecidos como clientes de Curitiba ou 54% dos clientes de Curitiba ou 21% da base total.

--	E alguns testes que trouxeram ensinamentos valiosos:

	SELECT COUNT(*)
	FROM clientes
	WHERE LOWER(cidade) = 'curitiba';
--	Trouxe 98, pois o LOWER não resolve o espaço no final do texto 'curitiba '.

	SELECT COUNT(*)
	FROM clientes
	WHERE REPLACE(LOWER(cidade), 'curitiba ', 'curitiba')
	AND REPLACE(LOWER(cidade), 'ctba', 'curitiba') = 'curitiba';
--	Trouxe 0, pois a lógica estava errada (AND pede que ambas as condições sejam satisfeitas,
--	diferente de OR, que pede que cada uma seja satisfeita de forma independente, e permite que a
--	linha avance caso uma das condições seja satisfeita), além da condição incompleta (como OR e AND
--	analisam condições, a construção da primeira parte da condição do AND não era, de fato, uma
--	condição). Retornava apenas um texto. Logo, no caso do AND, se um dos lados da condição é falso,
--	o resultado inteiro é falso. No SQLite, um texto usado como condição é convertido em número; 
--	'curitiba' vira 0, que é falso. No PostgreSQL, essa consulta daria erro.

	SELECT COUNT(TRIM(cidade))
	FROM clientes
	WHERE REPLACE(LOWER(cidade), 'ctba', 'curitiba' ) = 'curitiba';
--	Trouxe 126, pois embora a escrita seja SELECT → FROM → WHERE, a lógica de filtragem é outra, a
--	saber FROM → WHERE → SELECT. Assim, os 33 clientes de 'curitiba ' foram barrados no WHERE antes
--	de chegar ao SELECT, onde o TRIM estava.

-- =========================================
-- Semana 1 (07/12) - Onde está o dinheiro grande? E por que alguns pagamentos não têm valor?
-- =========================================

--	Quais são os 10 maiores contratos?

	SELECT id_contrato, id_cliente, empreendimento, valor_total
	FROM contratos
	ORDER BY valor_total DESC, id_contrato ASC
	LIMIT 10;
--	Fiz um teste antes, com LIMIT 12, para conferir se não havia algum empate no fim do Top-10, e o
--	resultado me mostrou que não, o corte em 10 limitava, de fato, os 10 maiores contratos da
--	carteira. O empreendimento com os contratos de maior valor é o Parque das Gralhas.


--	Existem pagamentos vazios? Se sim, quais são esses?
	SELECT id_pagamento, id_parcela, data_pagamento, valor_pago
	FROM pagamentos
	WHERE valor_pago IS NULL;
--	São 7 registros de pagamento sem valor (com data preenchida). Aqui vale um apontamento: não usei
--	WHERE valor_pago = NULL pois NULL não significa VAZIO, mas sim DESCONHECIDO, logo, a resposta
--	seria enganosa, pois retornaria sem nenhum pagamento vazio.
