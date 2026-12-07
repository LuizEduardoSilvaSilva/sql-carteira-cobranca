# SQL na carteira de cobrança

Estudo prático de SQL aplicado à análise de uma carteira de cobrança de loteamentos, com foco em
perguntas de negócio e em qualidade de dados. Cada semana tem um arquivo `.sql` com as consultas,
os resultados e o raciocínio por trás delas, inclusive os caminhos que não deram certo.

> **Base fictícia.** Nenhum dado aqui vem de empresa ou cliente real. A base é gerada pelo script
> `gerar_base.py`, com semente fixa (sempre gera a mesma base), e tem problemas de qualidade
> plantados de propósito, como os que aparecem em bases reais.
> O script foi gerado com apoio de IA generativa (Claude); as consultas e a análise são minhas.

## Por que este projeto

Trabalho com Excel há muitos anos e, mais recentemente, com Power BI. Nisso, abordei VBA e Power 
Query. Trabalho com ETL, mas sentia que faltava uma questão: eu já recebia os dados após uma 
primeira transformação, a saber, na própria base de dados. Vi alguns aspectos que poderiam ser mais
bem abordados numa etapa anterior. E isso me levou a buscar uma compreensão maior de SQL, dado que 
boa parte dos bancos de dados trabalham com essa linguagem.

## A base

Data de referência: **30/09/2026**. Seis tabelas:

| Tabela | O que guarda | Linhas |
|---|---|---|
| `clientes` | cidade, UF, segmento (PF/PJ) e data de cadastro | 400 |
| `contratos` | cliente, empreendimento, data, valor total e quantidade de parcelas | 471 |
| `parcelas` | contrato, número da parcela, vencimento e valor | 19.692 |
| `pagamentos` | parcela, data, valor pago e canal | 11.008|
| `campanhas` | campanhas de cobrança, tipo e período | 4 |
| `contatos_campanha` | contatos feitos em cada campanha e o resultado | 640 |

Relacionamentos:

```
clientes <- contratos <- parcelas <- pagamentos
campanhas <- contatos_campanha -> contratos
```

Um cliente pode ter vários contratos; um contrato tem 24, 36, 48 ou 60 parcelas; uma parcela pode
ter nenhum, um ou mais pagamentos. A tabela `pagamentos` não tem o cliente: para chegar nele é
preciso passar por parcelas e contratos.

## Como abrir

1. Baixe o `carteira.db`.
2. Abra no [DB Browser for SQLite](https://sqlitebrowser.org/) (gratuito).
3. Na aba **Execute SQL**, abra o arquivo da semana e rode as consultas (selecione o trecho e
   aperte Ctrl+Enter para rodar uma de cada vez).

Para recriar a base do zero: `python gerar_base.py`.

## Progresso

### Semana 1 · Explorar e filtrar
`SELECT`, `WHERE`, `DISTINCT`, `COUNT`, `ORDER BY`, `LIMIT`, `IS NULL`, funções de texto
(`TRIM`, `LOWER`, `REPLACE`). Arquivo: [`semana1.sql`](semana1.sql)

Principais achados:

- **Uma cidade, quatro grafias.** Curitiba aparece como `Curitiba`, `CURITIBA`, `Ctba` e
  `curitiba ` (com espaço no fim). O filtro óbvio, `cidade = 'Curitiba'`, encontra 73 clientes;
  tratando as grafias, são 159. O filtro ingênuo deixaria de fora 86 clientes, 54% dos clientes
  da cidade.
- **Um empreendimento contado duas vezes.** "Jardim das Araucárias" aparece com e sem acento, e a
  contagem simples mostra 5 empreendimentos onde existem 4.
- **Pagamentos sem valor.** 7 registros de pagamento têm data, mas não têm valor. Ficou a
  pergunta: essas parcelas foram pagas ou não?
- **Onde estão os maiores contratos.** Os 10 maiores contratos individuais são todos do Parque
  das Gralhas. Se ele também concentra o maior valor total, fica para a semana 2.
- **Uma amostra pequena engana.** Olhando só as 10 primeiras linhas, parecia que os contratos
  tinham 24 ou 36 parcelas. Na base inteira, são quatro prazos: 24, 36, 48 e 60.

Uma coisa que me chamou muito a atenção foi como a lógica de construção do SQL é parecida com a
das fórmulas do Excel: funções aninhadas, lidas de dentro para fora, com o resultado de uma servindo
de argumento para a outra. Os nomes mudam, mas a forma de pensar e de escrever é a mesma, e isso
facilitou bastante.

### Próximas semanas

| Semana | Tema |
|---|---|
| 2 | Agregações, `GROUP BY` e datas |
| 3 | `JOIN`s |
| 4 | `CASE`, subconsultas e CTEs |
| 5 | Funções de janela |
| 6 | PostgreSQL e Power BI lendo do banco |
| 7 | SQL Server Express |

## Arquivos

| Arquivo | Conteúdo |
|---|---|
| `carteira.db` | A base SQLite |
| `gerar_base.py` | Script que gera a base (o cabeçalho lista os problemas plantados) |
| `semana1.sql` | Consultas, resultados e comentários da semana 1 |

## Contato

- Luiz Eduardo Silva e Silva
- https://www.linkedin.com/in/luizsilvaesilva
- https://decisaocomdados.com.br/
