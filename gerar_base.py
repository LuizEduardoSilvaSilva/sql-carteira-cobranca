"""Gera carteira.db: base FICTÍCIA de carteira de cobrança de loteamentos.
Nada aqui vem de dados reais. Data de referência da base: 2026-09-30.
Armadilhas plantadas de propósito (para os "mistérios" do cronograma):
  - cidade escrita de jeitos diferentes (Curitiba / CURITIBA / Ctba / curitiba )
  - empreendimento com grafia duplicada ('Jardim das Araucarias' sem acento)
  - pagamentos duplicados (mesma parcela, mesmo valor, mesma data)
  - pagamento "fantasma" apontando para parcela inexistente
  - pagamentos com valor_pago nulo
"""
import random, sqlite3, os
from datetime import date, timedelta

random.seed(2026)
DB = "carteira.db"
if os.path.exists(DB):
    os.remove(DB)
con = sqlite3.connect(DB)
cur = con.cursor()

cur.executescript("""
CREATE TABLE clientes (
  id_cliente INTEGER PRIMARY KEY,
  cidade TEXT,
  uf TEXT,
  segmento TEXT,            -- 'PF' ou 'PJ'
  data_cadastro TEXT
);
CREATE TABLE contratos (
  id_contrato INTEGER PRIMARY KEY,
  id_cliente INTEGER REFERENCES clientes(id_cliente),
  empreendimento TEXT,
  data_contrato TEXT,
  valor_total REAL,
  qtd_parcelas INTEGER
);
CREATE TABLE parcelas (
  id_parcela INTEGER PRIMARY KEY,
  id_contrato INTEGER REFERENCES contratos(id_contrato),
  numero INTEGER,
  data_vencimento TEXT,
  valor REAL
);
CREATE TABLE pagamentos (
  id_pagamento INTEGER PRIMARY KEY,
  id_parcela INTEGER,
  data_pagamento TEXT,
  valor_pago REAL,
  canal TEXT
);
CREATE TABLE campanhas (
  id_campanha INTEGER PRIMARY KEY,
  nome TEXT,
  tipo TEXT,
  data_inicio TEXT,
  data_fim TEXT
);
CREATE TABLE contatos_campanha (
  id_contato INTEGER PRIMARY KEY,
  id_campanha INTEGER REFERENCES campanhas(id_campanha),
  id_contrato INTEGER REFERENCES contratos(id_contrato),
  data_contato TEXT,
  canal TEXT,
  resultado TEXT
);
""")

REF = date(2026, 9, 30)
cidades = [("Curitiba", "PR", 40), ("São José dos Pinhais", "PR", 12), ("Pinhais", "PR", 8),
           ("Colombo", "PR", 8), ("Araucária", "PR", 7), ("Ponta Grossa", "PR", 6),
           ("Joinville", "SC", 6), ("São Paulo", "SP", 5), ("Florianópolis", "SC", 4)]
var_ctba = ["Curitiba", "Curitiba", "Curitiba", "CURITIBA", "Ctba", "curitiba "]

def d(x): return x.isoformat()

# clientes
clientes = []
for i in range(1, 401):
    nome, uf, _ = random.choices(cidades, weights=[c[2] for c in cidades])[0]
    if nome == "Curitiba":
        nome = random.choice(var_ctba)
    seg = "PJ" if random.random() < 0.08 else "PF"
    cad = date(2019, 1, 1) + timedelta(days=random.randint(0, 1800))
    clientes.append((i, nome, uf, seg, d(cad)))
cur.executemany("INSERT INTO clientes VALUES (?,?,?,?,?)", clientes)

# contratos
emps = [("Residencial Aurora", 1.0, 0.10), ("Jardim das Araucárias", 1.3, 0.18),
        ("Vila Horizonte", 0.8, 0.30), ("Parque das Gralhas", 1.6, 0.12)]
contratos = []
cid = 0
risco = {}
for cli in clientes:
    for _ in range(1 if random.random() < 0.85 else 2):
        cid += 1
        nome, fator, r = random.choice(emps)
        grafia = nome
        if nome == "Jardim das Araucárias" and random.random() < 0.15:
            grafia = "Jardim das Araucarias"
        inicio = date(2023, 1, 1) + timedelta(days=random.randint(0, 900))
        n = random.choice([24, 36, 48, 60])
        valor = round(random.uniform(60000, 180000) * fator, -2)
        contratos.append((cid, cli[0], grafia, d(inicio), valor, n))
        risco[cid] = r * (2.2 if cli[3] == "PJ" else 1.0)
cur.executemany("INSERT INTO contratos VALUES (?,?,?,?,?,?)", contratos)

# parcelas + pagamentos
parcelas, pagamentos = [], []
pid = 0
canais = ["boleto", "boleto", "boleto", "pix", "pix", "debito_automatico"]
for c in contratos:
    cid, _, _, ini, valor, n = c
    ini = date.fromisoformat(ini)
    vp = round(valor / n, 2)
    inadimplente = random.random() < risco[cid]
    corte = random.randint(3, 20) if inadimplente else None
    for k in range(1, n + 1):
        pid += 1
        m = ini.month - 1 + k
        venc = date(ini.year + m // 12, m % 12 + 1, min(ini.day, 28))
        parcelas.append((pid, cid, k, d(venc), vp))
        if venc > REF:
            continue
        if inadimplente and k >= corte:
            continue  # parou de pagar
        if random.random() < 0.04:
            continue  # atraso pontual que ficou em aberto
        atraso = random.choice([0, 0, 0, -3, 2, 5, 12, 35]) if random.random() < 0.9 else random.randint(40, 120)
        dp = venc + timedelta(days=atraso)
        if dp > REF:
            continue
        pagamentos.append([pid, d(dp), vp, random.choice(canais)])
cur.executemany("INSERT INTO parcelas VALUES (?,?,?,?,?)", parcelas)

# armadilhas nos pagamentos
random.shuffle(pagamentos)
dups = [list(p) for p in pagamentos[:23]]          # 23 duplicados
for p in pagamentos[23:30]:
    p[2] = None                                     # 7 valores nulos
pagamentos += dups
pagamentos.append([999999, "2026-08-14", 1873.40, "pix"])  # o pagamento fantasma
pagamentos.sort(key=lambda p: p[1])
cur.executemany("INSERT INTO pagamentos (id_parcela, data_pagamento, valor_pago, canal) VALUES (?,?,?,?)",
                pagamentos)

# campanhas e contatos
camps = [(1, "Lembrete de vencimento", "lembrete", "2026-03-01", "2026-03-31"),
         (2, "Desconto de juros 50%", "desconto", "2026-05-01", "2026-05-31"),
         (3, "Renegociação de inverno", "renegociacao", "2026-07-01", "2026-07-31"),
         (4, "Lembrete pix", "lembrete", "2026-08-15", "2026-09-15")]
cur.executemany("INSERT INTO campanhas VALUES (?,?,?,?,?)", camps)
cont = []
cc = 0
for camp in camps:
    alvo = random.sample(range(1, cid + 1), 160)
    ini, fim = date.fromisoformat(camp[3]), date.fromisoformat(camp[4])
    taxa = {"lembrete": 0.15, "desconto": 0.35, "renegociacao": 0.25}[camp[2]]
    for ct in alvo:
        cc += 1
        dc = ini + timedelta(days=random.randint(0, (fim - ini).days))
        res = random.choices(["acordo", "sem_resposta", "recusa"], [taxa, 0.55, 0.45 - taxa + 0.0])[0]
        cont.append((cc, camp[0], ct, d(dc), random.choice(["whatsapp", "telefone", "email"]), res))
cur.executemany("INSERT INTO contatos_campanha VALUES (?,?,?,?,?,?)", cont)

con.commit()
for t in ["clientes", "contratos", "parcelas", "pagamentos", "campanhas", "contatos_campanha"]:
    print(t, cur.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0])
con.close()
