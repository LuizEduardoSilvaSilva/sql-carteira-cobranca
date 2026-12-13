-- =========================================
-- Semana 2 (08/12) - Quanto vale a carteira?
-- =========================================

--	Quanto vale a carteira e as suas particularidades? Número de contratos, valor total, ticket
--	médio, maior e menor contrato. E tudo numa consulta só.


	SELECT COUNT(*) AS total_contratos
	FROM contratos;
--	Total de Contratos: 471

	SELECT SUM(valor_total) AS valor_total_carteira
	FROM contratos;

--	Total da Carteira: 66.742.800,00

	SELECT AVG(valor_total) AS ticket_medio_carteira
	FROM contratos;

--	Ticket Médio da Carteira: 141.704,46

	SELECT MAX(valor_total) AS valor_max_carteira
	FROM contratos;

--	Valor Mais alto da Carteira: 285.800,00

	SELECT MIN(valor_total) AS valor_min_carteira
	FROM contratos;

--	Valor Mais baixo da Carteira: 48.200,00

	SELECT COUNT(*) AS total_contratos,
	ROUND(SUM(valor_total),2) AS total_carteira,
	ROUND(AVG(valor_total), 2) AS ticket_medio_carteira,
	ROUND(MAX(valor_total),2) AS valor_maximo_carteira,
	ROUND(MIN(valor_total),2) AS valor_minimo_carteira
	FROM contratos;

	SELECT ROUND(SUM(valor_pago), 2) AS total_recebido
	FROM pagamentos;
--	Total pago da Carteira: 41.172.345,69

--	Total de Contratos: 471
--	Total da Carteira: 66.742.800,00
--	Ticket Médio da Carteira: 141.704,46
--	Valor Mais alto da Carteira: 285.800,00
--	Valor Mais baixo da Carteira: 48.200,00
--	Total pago da Carteira: 41.172.345,69

--	Pensei em usar JOIN para juntar as colunas dos contratos e a coluna de pagamento, porém as duas
--	trabalham com granulidades diferentes (cada linha da tabela contrato traz um contrato, cada
--	linha da tabela pagamento é um pagamento). Ou seja, o JOIN repetiria várias vezes o mesmo
--	contrato, pois este possui vários pagamentos. Por isso agreguei cada tabela, e só depois juntei
--	o resultado.

	SELECT
		COUNT(*) AS total_contratos,
		ROUND(SUM(valor_total),2) AS total_valor_carteira,
		ROUND(AVG(valor_total), 2) AS ticket_medio_carteira,
		ROUND(MAX(valor_total),2) AS valor_maximo_carteira,
		ROUND(MIN(valor_total),2) AS valor_minimo_carteira,
		(SELECT ROUND(SUM(valor_pago), 2) FROM pagamentos) AS total_recebido
	FROM contratos;

--	Poderia ter usado UNION, mas ele traz as informações empilhadas, em formato de coluna, diferente
--	de subconsultas. Outro aspecto (corrigível) é de que o UNION utiliza a mesma quantidade de
--	colunas para empilhar. Da forma que está, daria erro, pois uso uma coluna de Pagamentos, e 5 de
--	Contratos. Poderia criar uma coluna de nome para cada consulta, ficando, por exemplo: Ticket
--	médio(coluna 1) - 141.704,46(coluna 2). Auxilia na visualização de relatórios, mas ainda não é o
--	foco do estudo. Ainda tem a questão da diferença entre UNION e UNION ALL. UNION remove linhas
--	duplicadas, já o UNION ALL mantém tudo. Ou seja, UNION ALL é mais indicado para consultas
--	verticais, e subconsulta para resumos horizontais.

--	Aqui, passei pela curiosidade de calcular total_recebido / total_valor_carteira (que mostraria o
--	percentual recebido), porém ele me traria uma informação valiosa, mas que pode ser entendida
--	erradamente. A informação valiosa é o valor que ainda falta a receber nesta carteira. A que pode
--	ser entendida erradamente é que esse valor a receber seria, necessariamente, inadimplência.
--	Daria 62% recebido. O que falta receber (~38%) é o valor das parcelas ainda não pagas, tanto as
--	vencidas quanto as a vencer. Por incluir as que ainda vão vencer, esse valor não representa a
--	inadimplência. Tem ainda a questão dos registros de pagamento que aparecem com valor NULL. Isso
--	significa que o valor de recebidos pode estar levemente subestimado, pois o SUM ignora valores
--	NULL.


-- =========================================
-- Semana 2 (09/12) - Qual loteamento concentra o dinheiro?
-- =========================================


	SELECT REPLACE(empreendimento, 'Jardim das Araucarias', 'Jardim das Araucárias')
	AS nome_empreendimento,
	ROUND(SUM(valor_total), 2) AS valor_total_empreendimento
	FROM contratos
	GROUP BY REPLACE(empreendimento, 'Jardim das Araucarias', 'Jardim das Araucárias')
	ORDER BY valor_total_empreendimento DESC;

--	Parque das Gralhas - 23.676.200,00
--	Jardim das Araucárias - 17.356.200,00
--	Residencial Aurora - 13.883.900,00
--	Vila Horizonte - 11.826.500,00
--	Aqui, novamente, preferi juntar as grafias de Jardim das Araucarias e Jardim das Araucárias na
--	consulta, sem alterar a base.

--	O Parque das Gralhas é maior, mas por quê? Porque possui mais contratos, ou pelo ticket médio?

	SELECT REPLACE(empreendimento, 'Jardim das Araucarias', 'Jardim das Araucárias')
	AS nome_empreendimento,
	ROUND(SUM(valor_total), 2) AS valor_total_empreendimento,
	COUNT(id_contrato) AS total_de_contratos,
	ROUND(AVG(valor_total), 2) AS ticket_medio_empreendimento
	FROM contratos
	GROUP BY REPLACE(empreendimento, 'Jardim das Araucarias', 'Jardim das Araucárias')
	ORDER BY valor_total_empreendimento DESC;

--	O Parque das Gralhas lidera principalmente pelo tamanho dos contratos: ticket médio de R$ 190,9
--	mil, 21% acima do segundo colocado. A quantidade de contratos é só um pouco maior (124, contra
--	110 a 119 nos demais).

--	Extra: Busca pela Inadimplência:

--	Filtragem por Data de Vencimento (30/09/26) = inadimplência e pagamentos futuros

	SELECT COUNT(*) AS total_de_parcelas,
	ROUND(SUM(valor), 2) AS valor_parcelas,
	CASE
	WHEN data_vencimento >= '2026-09-30' THEN 'Parcelas A Vencer'
	ELSE 'Parcelas Vencidas'
	END AS venc_30_09
	FROM parcelas
	GROUP BY venc_30_09
	ORDER BY valor_parcelas DESC;

--	17.679.469,98 A vencer
--	49.063.331,10 Vencidos
--	66.742.801,08 Total
--	19.692 parcelas. 6.490 a vencer e 13.202 vencidas ou pagas.

--	A soma das parcelas dá 66.742.801,08; a dos contratos, 66.742.800,00. Sobra 1,08. Quando o valor
--	de um contrato é dividido em parcelas, os centavos de arredondamento se acumulam. Lembrando que
--	o total pago da carteira, já sabemos, foi de 41.172.345,69. Existe uma diferença de
--	7.890.985,41, entre o total pago da carteira e o total de vencidos. Poderia ser a Inadimplência?
--	Aqui, ainda não retirei as parcelas que constam na tabela pagamentos. Ou seja, aqui traz o valor
--	total do que tem a vencer e do que já passou, mas que não necessariamente foi pago.

--	SOBRE INADIMPLÊNCIAS
	SELECT COUNT(id_parcela) AS total_de_parcelas,
	ROUND(((SUM(valor)) * 100.0)/
	(SELECT (SUM(valor)) FROM parcelas
	WHERE id_parcela NOT IN
	(SELECT id_parcela FROM pagamentos)), 2)  AS pct_saldo_a_receber,
	ROUND(SUM(valor), 2) AS valor_parcelas,
	CASE
	WHEN data_vencimento >= '2026-09-30' THEN 'Parcelas A Vencer'
	ELSE 'Inadimplência'
	END AS venc_30_09
	FROM parcelas
	WHERE id_parcela NOT IN (SELECT id_parcela FROM pagamentos)
	GROUP BY venc_30_09
	ORDER BY valor_parcelas DESC;

--	17.679.469,98 A Vencer (69%)
--	7.942.344,08 Inadimplência (31%)
--	Tinha feito o cálculo com o denominador sendo parcelas - pagamentos, porém isso não representava
--	a soma das parcelas não pagas, e onde existe a diferença de R$ 51 mil, logo os percentuais davam
--	100,20%. Agora, já faço o cálculo da porcentagem com base no total das parcelas não pagas. 8.708
--	parcelas não pagas. 2.218 em inadimplência e 6.490 a vencer. 10.984 parcelas pagas. Porém,
--	existem 11.008 pagamentos lançados. 24 registros de pagamento a mais do que parcelas pagas.
--	Aqui, usando o NOT IN, as 7 parcelas NULL contam como pagas, pois aparecem em pagamentos e o NOT
--	IN as exclui, mas somam valor 0 no recebido. Existe uma diferença de 51.358,67 entre o que
--	poderia ser a Inadimplência e o que, de fato, não foi pago. E aqueles 7 pagamentos NULL na
--	tabela pagamentos apontam para a outra direção: Os 7 pagamentos NULL deixam o recebido menor, o
--	que aumentaria o 'vencido-recebido'. Mesmo assim, ele deu menor que a inadimplência real. Logo,
--	algo está inflando o recebido. Podem ser várias coisas, mas olharei com mais cuidado na semana
--	4. Mas tenho que conferir se, realmente, 1 parcela corresponde a 1 pagamento, e se cada
--	pagamento corresponde a uma parcela que realmente existe.

-- =========================================
-- Semana 2 (10/12) - Quais cidades têm mais de 20 clientes?
-- =========================================

	SELECT cidade,
	COUNT(*) AS total_clientes
	FROM clientes
	GROUP BY cidade;

--	Curitiba: 73, São José dos Pinhais: 56, Araucária: 38, Pinhais: 35, curitiba : 33, Colombo: 33,
--	Ponta Grossa: 32, Ctba: 28, CURITIBA: 25, São Paulo: 20, Joinville: 20, Florianópolis: 7.
--	Somando as cidades: 73+56+38+35+33+33+32+28+25+20+20+7= 400.

	SELECT COUNT(id_cliente) AS total_clientes
	FROM clientes;

--	400 clientes

	SELECT REPLACE(LOWER(TRIM(cidade)), 'ctba', 'curitiba') AS cidade,
	COUNT(*) AS clientes_por_cidade
	FROM clientes
	GROUP BY REPLACE(LOWER(TRIM(cidade)), 'ctba', 'curitiba')
	ORDER BY clientes_por_cidade DESC;

--	curitiba: 159, são josé dos pinhais: 56, araucária: 38, pinhais: 35, colombo: 33, ponta grossa:
--	32, são paulo: 20, joinville: 20, florianópolis: 7. Somando as cidades:
--	159+56+38+35+33+32+20+20+7= 400. Nenhum cliente se perdeu nesse cálculo.

--	Aqui, importante lembrar que o LOWER torna o nome de todas as cidades em letras minúsculas. Para
--	uma análise, não tem problema, mas para um relatório, sim. Voltarei a esse aspecto na semana 4.

	SELECT REPLACE(LOWER(TRIM(cidade)), 'ctba', 'curitiba') AS cidade,
	COUNT(*) AS clientes_por_cidade
	FROM clientes
	GROUP BY REPLACE(LOWER(TRIM(cidade)), 'ctba', 'curitiba')
	HAVING COUNT(*) >= 20
	ORDER BY clientes_por_cidade DESC;

--	curitiba: 159, são josé dos pinhais: 56, araucária: 38, pinhais: 35, colombo: 33, ponta grossa:
--	32, são paulo: 20, joinville: 20.

--	Embora a pergunta seja quais cidades têm mais de 20 clientes, como São Paulo e Joinville possuem
--	exatamente 20 clientes, preferi incluí-las (usando o maior ou igual) para não perdermos essa
--	informação e a decisão ser tomada com essa informação extra.

	SELECT cidade,
	COUNT(*) AS clientes_por_cidade
	FROM clientes
	GROUP BY cidade
	HAVING COUNT(*) >= 20
	ORDER BY clientes_por_cidade DESC;

--	Curitiba: 73, São José dos Pinhais: 56, Araucária: 38, Pinhais: 35, curitiba : 33, Colombo: 33,
--	Ponta Grossa: 32, Ctba: 28, CURITIBA: 25, São Paulo: 20, Joinville: 20.

--	Aqui tem um aspecto fundamental sobre o HAVING. Ele filtra os grupos da forma que eles aparecem
--	na base de dados. Ou seja, percebemos que Curitiba volta a aparecer com 4 grafias diferentes
--	(mostrando 11 cidades, quando, na verdade, são 8). Parece que a diferença de clientes entre
--	Curitiba e São José dos Pinhais não é tão grande (73 a 56), quando, na verdade, é de 159 a 56
--	(Curitiba tem quase o triplo de clientes de São José dos Pinhais). E o ponto mais importante: o
--	HAVING teria filtrado qualquer cidade com menos de 20 clientes. Uma cidade com 21 clientes
--	divididos em duas grafias sumiria da filtragem. Cidades maiores poderiam aparecer com menos
--	clientes do que realmente têm. Assim, a filtragem por grupo só é confiável quando os grupos
--	estão limpos antes de serem filtrados.

-- =========================================
-- Semana 2 (11/12) - Quanto vence por mês?
-- =========================================

	SELECT COUNT(id_parcela) AS parcelas_por_dia,
	STRFTIME('%d', (data_vencimento)) AS dias_de_vencimento
	FROM parcelas
	GROUP BY STRFTIME('%d', (data_vencimento))
	ORDER BY dias_de_vencimento ASC;
--	Dia 1: 672, dia 2: 552, dia 3: 1008, dia 4: 552, dia 5: 1140, dia 6: 384, dia 7: 828, dia 8:
--	480, dia 9: 588, dia 10: 408, dia 11: 708, dia 12: 876, dia 13: 420, dia 14: 684, dia 15: 696,
--	dia 16: 804, dia 17: 624, dia 18: 840, dia 19: 588, dia 20: 768, dia 21: 660, dia 22: 588, dia
--	23: 540, dia 24: 492, dia 25: 780, dia 26: 432, dia 27: 492, dia 28: 2088.
--	19.692 parcelas. Nenhuma se perdeu.


	SELECT COUNT(id_parcela) AS total_parcelas,
	STRFTIME('%m', (data_vencimento)) AS meses_de_vencimento
	FROM parcelas
	GROUP BY STRFTIME('%m', (data_vencimento))
	ORDER BY meses_de_vencimento ASC;
--	Janeiro: 1641, fevereiro: 1641, março: 1641, abril: 1641, maio: 1641, junho: 1641, julho: 1641,
--	agosto: 1641, setembro: 1641, outubro: 1641, novembro: 1641, dezembro: 1641. 19.692 parcelas.
--	Nenhuma se perdeu.

--	Bom, as parcelas são todas múltiplos de 12 (24, 36, 48 e 60), então contratos em 24 vezes
--	passarão por janeiro 2 vezes, 36 vezes passarão por janeiro 3 vezes, 48 vezes passarão por
--	janeiro 4 vezes e 60 vezes passarão por janeiro 5 vezes. Ou seja, o cronograma de vencimentos
--	não possui sazonalidade possível. Não é sinal de estabilidade do negócio, e sim consequência das
--	regras dos contratos. Neste caso, sazonalidade deve ser buscada no comportamento de pagamentos,
--	e não na expectativa de vencimentos. Aprofundarei essa análise na semana 4.

	SELECT COUNT(id_parcela) AS total_parcelas,
	STRFTIME('%Y', (data_vencimento)) AS anos_de_vencimento
	FROM parcelas
	GROUP BY STRFTIME('%Y', (data_vencimento))
	ORDER BY anos_de_vencimento ASC;
--	2023: 1077, 2024: 3430, 2025: 5155, 2026: 4541, 2027: 3115, 2028: 1683, 2029: 625, 2030: 66.
--	19.692 parcelas. Nenhuma se perdeu.

--	Aqui é fundamental lembrar que existem anos em que a base não está completa, no caso 2023 e
--	2030.

	SELECT STRFTIME('%m', (data_vencimento)) AS meses_de_vencimento,
	COUNT(id_parcela) AS total_parcelas,
	SUM(valor) AS valor_vencimentos
	FROM parcelas
	GROUP BY meses_de_vencimento;
--	Todos os meses tem um valor de vencimentos total de 5.561.900,09, distribuídos em 1641 parcelas.
--	Podemos perceber que dentro de cada contrato, todas as parcelas têm o mesmo valor
--	(valor total ÷ número de parcelas). Então cada contrato possui exatamente o mesmo valor em cada
--	mês do calendário. Somando os 471 contratos, todo mês recebe a mesma quantidade:
--	19.692 parcelas ÷ 12 = 1.641 por mês; 66.742.801,08 ÷ 12 = 5.561.900,09 por mês.

	SELECT STRFTIME('%d', (data_vencimento)) AS dias_de_vencimento,
	COUNT(id_parcela) AS total_parcelas,
	SUM(valor) AS valor_vencimentos
	FROM parcelas
	GROUP BY dias_de_vencimento
	ORDER BY valor_vencimentos DESC;

--	Aqui vemos que o dia com mais vencimentos é o dia 28, com o total de 8.653.999,80,
--	distribuídos em 2.088 parcelas.

--	Dia 28 costuma ser, de fato, o maior, pois é normal aglutinar os vencimentos de 29,30 e 31 no
--	dia 28, para evitar problemas com dias de mês diferentes e anos bissextos.


	SELECT STRFTIME('%Y', (data_vencimento)) AS anos_de_vencimento,
	COUNT(id_parcela) AS total_parcelas,
	SUM(valor) AS valor_vencimentos
	FROM parcelas
	GROUP BY anos_de_vencimento
	ORDER BY valor_vencimentos DESC;

--	Aqui, vemos que o ano de maior valor de vencimentos é 2025, com o total de 19.268.064,46,
--	distribuídos em 5155 parcelas.

	SELECT STRFTIME('%m', (data_vencimento)) AS meses_de_vencimento,
	STRFTIME('%Y', (data_vencimento)) AS anos_de_vencimento,
	COUNT(id_parcela) AS total_parcelas,
	SUM(valor) AS valor_vencimentos
	FROM parcelas
	GROUP BY meses_de_vencimento, anos_de_vencimento
	ORDER BY valor_vencimentos DESC;

--	Vemos então que o mês de maior vencimento é junho de 2025, com um valor de 1.649.778,24, em
--	um total de 442 parcelas, seguido de perto por julho de 2025, com um valor de 1.648.877,81,
--	em um total de 447 parcelas. Fechando nosso Top-3, temos agosto de 2025, com um valor de
--	1.642.202,81, em um total de 445 parcelas.

	SELECT STRFTIME('%Y-%m', (data_vencimento)) AS mes_ano_vencimento,
	COUNT(id_parcela) AS total_parcelas,
	SUM(valor) AS valor_vencimentos
	FROM parcelas
	WHERE data_vencimento BETWEEN '2026-01-01' AND '2026-12-31'
	GROUP BY mes_ano_vencimento
	ORDER BY mes_ano_vencimento ASC;

--	Jan/26: 431 parcelas e 1.553.290,31 em vencimentos
--	Fev/26: 425 parcelas e 1.527.650,03 em vencimentos
--	Mar/26: 411 parcelas e 1.453.165,29 em vencimentos
--	Abr/26: 403 parcelas e 1.417.244,46 em vencimentos
--	Mai/26: 396 parcelas e 1.366.640,29 em vencimentos
--	Jun/26: 385 parcelas e 1.306.730,57 em vencimentos
--	Jul/26: 374 parcelas e 1.244.061,12 em vencimentos
--	Ago/26: 361 parcelas e 1.171.276,40 em vencimentos
--	Set/26: 354 parcelas e 1.142.316,67 em vencimentos
--	Out/26: 346 parcelas e 1.103.529,17 em vencimentos
--	Nov/26: 331 parcelas e 1.037.658,33 em vencimentos
--	Dez/26: 324 parcelas e 1.011.241,66 em vencimentos
--	Percebemos uma queda contínua nos vencimentos, mês a mês. Saindo de 1,55 milhão em janeiro para
--	1,01 milhão em dezembro. O que pode ter acontecido? Conferirei os contratos anteriores, ou seja,
--	de 2025, para entender o que aconteceu.

--	Poderia usar a ordenação %m,%Y, mas só funcionaria nesse caso, focado apenas em um ano(o que
--	quero responder), mas não funcionaria com vários anos, pois a ordenação considera o mês
--	primeiro. Logo, o mais seguro é usar %Y-%m.

	SELECT MIN(STRFTIME('%d', (data_vencimento))) AS menor_dia_vencimento,
	MAX(STRFTIME('%d', (data_vencimento))) AS maior_dia_vencimento,
	STRFTIME('%Y-%m', (data_vencimento)) AS mes_ano_vencimento,
	COUNT(id_parcela) AS total_parcelas
	FROM parcelas
	GROUP BY mes_ano_vencimento
	ORDER BY mes_ano_vencimento ASC;

--	O primeiro vencimento é fevereiro de 2023 e o último vencimento é em junho de 2030. Ou seja, as
--	bases de 2023 e 2030 são incompletas, em relação às outras. 2030 conta com 6 meses a menos, e
--	2023 com 1 mês a menos. Além disso, o último dia de vencimentos em 06/2030 é dia 19, e já vimos
--	que o dia com maior vencimento é o dia 28, na maioria dos meses.

	SELECT COUNT(DISTINCT(STRFTIME('%m', (data_vencimento)))) AS mes,
	STRFTIME('%Y', (data_vencimento)) AS ano_vencimento
	FROM parcelas
	GROUP BY ano_vencimento
	ORDER BY ano_vencimento ASC;

--	Aqui percebemos que 2023 e 2030 possuem 1 e 6 meses a menos, respectivamente, em relação ao
--	total do ano.

	SELECT COUNT(DISTINCT(STRFTIME('%d', (data_vencimento)))) AS dia,
	STRFTIME('%Y', (data_vencimento)) AS ano_vencimento
	FROM parcelas
	GROUP BY ano_vencimento
	ORDER BY ano_vencimento ASC;

--	Aqui percebemos também que 2029 e 2030 possuem 1 e 13 dias a menos, respectivamente, em relação
--	aos outros anos.


	SELECT MIN(STRFTIME('%d', (data_contrato))) AS menor_dia_contrato,
	MAX(STRFTIME('%d', (data_contrato))) AS maior_dia_contrato,
	STRFTIME('%Y-%m', (data_contrato)) AS mes_ano_contrato,
	COUNT(id_contrato) AS total_contratos
	FROM contratos
	GROUP BY mes_ano_contrato
	ORDER BY mes_ano_contrato ASC;

--	O último contrato foi assinado em 19-06-2025, logo os vencimentos tendem a cair, quanto mais
--	próximos estão de 2030. Ou seja, aparenta ser o run-off da carteira, e explica alguns pontos já
--	observados nessa análise: O pico em meados de 2025. 2025 como o ano de maior volume. A queda de
--	cerca de 35% ao longo de 2026 e o fim em junho de 2030, além dos poucos dias distintos em 2029 e
--	2030.

	SELECT REPLACE(empreendimento, 'Jardim das Araucarias', 'Jardim das Araucárias')
	AS empreendimento,
	MAX(data_contrato) AS ultimo_contrato
	FROM contratos
	GROUP BY REPLACE(empreendimento, 'Jardim das Araucarias', 'Jardim das Araucárias')
	ORDER BY ultimo_contrato ASC;

--	Como podemos observar, todos os empreendimentos têm seu último contrato entre 30 de maio a 19 de
--	junho de 2025. Isso leva a crer que não foi um esgotamento dos empreendimentos, mas sim outro
--	fator, que deve ser questionado. Como não temos os dados sobre o estoque dos empreendimentos,
--	fica aqui um indicador indireto sobre as últimas vendas.

-- =========================================
-- Semana 2 (11/12) - Quanto foi recebido por canal de pagamento?
-- =========================================

	SELECT REPLACE(canal, 'debito_automatico', 'debito automatico') AS forma_de_pagamento,
	COUNT(id_pagamento) AS qtde_pagamentos,
	ROUND(SUM(valor_pago), 2) AS total_pago
	FROM pagamentos
	GROUP BY REPLACE(canal, 'debito_automatico', 'debito automatico')
	ORDER BY total_pago DESC;

--	Boleto: 20.624.869,12 em 5537 pagamentos
--	Pix: 13.579.726,73 em 3616 pagamentos
--	Débito Automático: 6.967.749,84 em 1855 pagamentos
--	Total: 41.172.345,69 em 11.008 pagamentos.

--	Bateu com o total recebido, e bateu com o total de pagamentos também conhecidos.

	SELECT REPLACE(canal, 'debito_automatico', 'debito automatico') AS forma_de_pagamento,
	COUNT(id_pagamento) AS qtde_pagamentos
	FROM pagamentos
	WHERE valor_pago IS NULL
	GROUP BY REPLACE(canal, 'debito_automatico', 'debito automatico');

--	Dos pagamentos nulos, 3 foram em Boleto, e 4 no Pix.
--	Os 7 pagamentos sem valor estão só no boleto e no pix, e nenhum no débito automático.
--	Lembrando que o débito automático é lançado pelo próprio sistema bancário, e os outros
--	costumam passar por conciliação ou digitação manual, é algo a ser analisado futuramente.

	SELECT
		REPLACE(canal, 'debito_automatico', 'debito automatico') AS forma_de_pagamento,
		COUNT(*) AS qtde_pagamentos,
		COUNT(valor_pago) AS qtde_pagamentos_efetivos,
		COUNT(*) - COUNT(valor_pago) AS qtde_sem_valor,
		ROUND(SUM(valor_pago), 2) AS total_pago,
		ROUND((SUM(valor_pago)) * 100.0 / (SELECT (SUM(valor_pago)) FROM pagamentos), 2)
		AS percentual
	FROM pagamentos
	GROUP BY REPLACE(canal, 'debito_automatico', 'debito automatico')
	ORDER BY ROUND(SUM(valor_pago), 2) DESC;

--	Podemos perceber que, primeiro, novamente, Boleto com 3 e Pix com 4 recebimentos sem valor.
--	Também percebemos que Boletos correspondem a 50% de todos os recebimentos, o que é muito
--	expressivo. Seguido por Pix (32,98%) e terminando com Débito Automático (16,92%) E lembrando que
--	a somatória dá 99,99% devido aos arredondamentos feitos na consulta. Facilita a visualização e
--	não é falta de dados ou contagem incorreta.

-- =========================================
-- Semana 2 (11/12) - Conclusões da Semana:
-- =========================================

--	Dados gerais da Carteira:
--	Total da Carteira é de R$ 66,7 milhões. Os valores recebidos correspondem a 62% desse total.
--	Inadimplência de R$ 7,9 milhões, em 2.218 parcelas. Isso corresponde a 31% do total ainda
--	restante da Carteira. Ainda há R$ 17,7 milhões a vencer até junho de 2030, que corresponde a 69%
--	do total ainda restante da Carteira.

--	Os meses de junho, julho e agosto de 2025 são os que possuem maiores vencimentos esperados.
--	Também percebemos uma queda nos vencimentos esperados a partir de meados de 2025, e de 35% ao
--	longo de 2026. Isso se deve ao fato de que os últimos contratos assinados foram em maio e junho
--	de 2025. Sem dados de estoque, usamos um indicador indireto: as últimas vendas dos quatro
--	empreendimentos ocorreram entre 30/05 e 19/06/2025. Essa parada nas vendas não tende a ser por
--	esgotamento dos empreendimentos, então cabe análise mais aprofundada.

--	Parque das Gralhas é o empreendimento que concentra o maior valor devido ao seu ticket médio 21%
--	maior do que o do segundo. Número de contratos não explica, pois a diferença é baixa.

--	Curitiba, São José dos Pinhais, Araucária, Pinhais, Colombo, Ponta Grossa, São Paulo e Joinville
--	possuem 20 ou mais clientes. Curitiba corresponde a 40% da base, com 159 clientes, porém, usando
--	o filtro direto, esse número caía para 73, devido a diferentes grafias.

--	Boleto é o maior canal no valor e na quantidade de pagamentos.
--	Boleto representa 50%, Pix 33% e Débito Automático representa 17% do valor recebido.
--	Boleto possui 3 lançamentos sem valor. Os outros 4 foram no Pix. Cabe buscar o que aconteceu.

--	Existe uma diferença de R$ 51 mil: algo infla o recebido (24 pagamentos a mais do que parcelas
--	pagas); a investigar na semana 4.