# Coleções Nerd

Aplicativo mobile desenvolvido em Flutter para cadastro e gerenciamento de coleções pessoais de itens, com persistência local via SQLite.

---

## Como Rodar o Projeto

**Pré-requisitos:**
- Flutter SDK >= 3.0.0
- Dart SDK >= 3.0.0

---

## Funcionalidades

- Cadastrar coleção (nome, descrição, tipo)
- Listar todas as coleções cadastradas
- Visualizar itens de uma coleção
- Adicionar item à coleção (nome, descrição, valor, condição, data de aquisição)
- Editar e excluir coleções e itens
- Valor total da coleção calculado automaticamente
- Dados persistidos localmente — mantidos ao reiniciar o app

---

## Estrutura do Projeto

```
lib/
├── controller/
│   ├── colecao_controller.dart   # Gerencia estado e operações das coleções
│   └── item_controller.dart      # Gerencia estado e operações dos itens
|   └── theme_controller.dart     # Gerencia estado do modo Dark/Claro
├── model/
│   ├── colecao.dart              # Modelo de Coleção (toMap, fromMap, copyWith)
│   └── item.dart                 # Modelo de Item (toMap, fromMap, copyWith)
├── service/
│   └── service.dart              # DatabaseHelper — conexão e CRUD com SQLite e login/cadastro
├── view/
│   ├── home_screen.dart          # Tela principal — lista de coleções
│   └── colecao_screen.dart       # Tela de detalhes — itens da coleção
|   └── login_screen.dart         # Tela de escolha
└── main.dart                     # Ponto de entrada e configuração dos Providers
```

---

## Documentação de Requisitos de Software (DRS)

**Padrão de Referência:** ISO/IEC/IEEE 29148:2018 — **Versão:** 1.0

---

### 1. Introdução

#### 1.1 Finalidade

Este documento especifica os requisitos do aplicativo **Coleções Nerd**, um sistema mobile para cadastro e gerenciamento de coleções pessoais de itens (Moedas, Selos, HQs, Cards, Figuras, entre outros), desenvolvido em Flutter com persistência local via SQLite.

#### 1.2 Escopo do Sistema

O aplicativo é destinado a colecionadores que desejam organizar digitalmente seu acervo.

- **No escopo:** Cadastro offline, persistência em banco relacional local (SQLite), validação de formulários, cálculo de valor total da coleção.
- **Fora do escopo:** Autenticação de usuários, sincronização em nuvem, notificações push, importação/exportação de dados.

---

### 2. Descrição Geral

#### 2.1 Perspectiva do Produto

Opera de forma autônoma em dispositivos Android, sem dependência de servidores externos. A arquitetura segue separação em camadas: `model`, `controller`, `service` e `view`.

#### 2.2 Funções do Produto

- Manter registro de Coleções (CRUD)
- Manter registro de Itens vinculados a uma Coleção (CRUD)
- Calcular valor total dos itens de cada coleção

#### 2.3 Usuário-Alvo

Colecionador com nível básico de instrução digital que deseja catalogar e acompanhar seu acervo de forma simples e offline.

---

### 3. Requisitos do Sistema

#### 3.1 Requisitos Funcionais (RF)

| ID | Requisito | Descrição | Prioridade |
|---|---|---|---|
| RF-001 | Cadastrar Coleção | O sistema deve permitir inserir uma coleção com nome, descrição e tipo | Essencial |
| RF-002 | Listar Coleções | A tela inicial deve exibir todas as coleções cadastradas | Essencial |
| RF-003 | Visualizar Itens | Ao selecionar uma coleção, o sistema exibe todos os itens cadastrados nela | Essencial |
| RF-004 | Adicionar Item | O sistema deve permitir adicionar um item à coleção com nome, descrição, valor, condição e data de aquisição | Essencial |
| RF-005 | Editar Registro | O sistema deve permitir editar coleções e itens já cadastrados | Essencial |
| RF-006 | Excluir Registro | O sistema deve permitir excluir coleções (e seus itens em cascata) e itens individualmente | Essencial |
| RF-007 | Valor Total | O sistema deve calcular e exibir o valor total dos itens de cada coleção | Desejável |
| RF-008 | Persistência Local | Todos os dados devem ser salvos permanentemente no SQLite do dispositivo | Essencial |

#### 3.2 Requisitos Não Funcionais (RNF)

| ID | Requisito | Descrição | Categoria |
|---|---|---|---|
| RNF-001 | Portabilidade | O app deve rodar em Android 8.0 ou superior | Portabilidade |
| RNF-002 | Desempenho | O carregamento de listas não deve exceder 2 segundos | Eficiência |
| RNF-003 | Disponibilidade | O app deve funcionar 100% offline | Confiabilidade |
| RNF-004 | Arquitetura | O código deve respeitar a separação em camadas: `model`, `controller`, `service`, `view` | Manutenibilidade |

---

### 4. Diagramas

#### 4.1 Diagrama de Casos de Uso

```mermaid
graph TD
    Usuario["Colecionador"]

    Usuario --> UC1[RF-001: Cadastrar Coleção]
    Usuario --> UC2[RF-002: Listar Coleções]
    Usuario --> UC3[RF-003: Visualizar Itens da Coleção]
    Usuario --> UC4[RF-004: Adicionar Item]
    Usuario --> UC5[RF-005: Editar Registro]
    Usuario --> UC6[RF-006: Excluir Registro]

    UC3 -->|Include| UC7(Exibir Valor Total)
```

#### 4.2 Diagrama de Classes

Relacionamento entre Coleção e Item: **1 para muitos (1:N)**

```mermaid
classDiagram

    class Colecao {
        +int? id
        +String nome
        +String descricao
        +String tipo
        +DateTime dataCriacao
        +toMap() Map
        +fromMap(Map) Colecao
        +copyWith() Colecao
    }

    class Item {
        +int? id
        +int colecaoId
        +String nome
        +String descricao
        +DateTime dataAquisicao
        +double valor
        +String condicao
        +String? fotoPath
        +toMap() Map
        +fromMap(Map) Item
        +copyWith() Item
    }

    class Usuarios{
        +int id
        +String usuario
        +String senha
    }

    Colecao "1" --> "0..*" Item : possui
```

#### 4.3 Diagrama de Fluxo — Adicionar Item

```mermaid
graph LR
    A([Início: Tela da Coleção]) --> B[Clicar em '+']
    B --> C[Abrir formulário de novo item]
    C --> D[Preencher nome, descrição, valor, condição e data]
    D --> E{Campos obrigatórios preenchidos?}
    E -- Não --> F[Manter formulário aberto]
    F --> D
    E -- Sim --> G[Acionar ItemController.adicionarItem]
    G --> H[Chamar DatabaseHelper.inserirItem]
    H --> I[Gravar na tabela 'itens' do SQLite]
    I --> J[Atualizar lista e valor total na tela]
    J --> K([Fim])
```

---

## Dependências

```yaml
sqflite: ^2.3.3+1
path: ^1.9.0
provider: ^6.1.2
```