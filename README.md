# Linux Access Auditor

Ferramenta de linha de comando desenvolvida em Bash para inventário de usuários, grupos e auditoria básica de permissões em sistemas Linux.

## Objetivo

Aplicar conhecimentos de administração Linux, programação em Bash, automação e segurança da informação no desenvolvimento de uma ferramenta que auxilie a identificação de contas, grupos sensíveis e permissões potencialmente excessivas.

O projeto realiza consultas e apresenta informações para análise, sem modificar as configurações do sistema.

## Funcionalidades

### Identificação do ambiente

- Identificação do usuário atual.
- Identificação do hostname e diretório de trabalho.
- Coleta de UID e GID.
- Identificação da execução com privilégios de root.

### Inventário de usuários

- Leitura dos registros locais de `/etc/passwd`.
- Identificação de usuários, UID, GID, diretório pessoal e shell.
- Classificação de contas conforme faixas convencionais de UID.

### Inventário de grupos

- Leitura dos registros locais de `/etc/group`.
- Identificação de grupos, GID e membros explícitos.
- Sinalização de grupos com acessos potencialmente sensíveis, como `sudo`, `docker`, `adm` e `disk`.

### Auditoria de permissões

- Consulta de metadados de arquivos e diretórios.
- Identificação do tipo, proprietário e grupo.
- Exibição de permissões octais e simbólicas.
- Identificação de permissões de escrita concedidas ao grupo ou a outros.
- Identificação de permissões `777`.
- Suporte a caminhos com espaços e links simbólicos válidos.

### Tratamento de falhas

- Validação do caminho informado.
- Verificação do resultado das principais operações de coleta.
- Continuidade das demais etapas após falhas detectadas.
- Consolidação do código de saída da auditoria.

## Demonstração

### Identificação do ambiente

![Identificação do ambiente](./assets/environment.png)

*Hostname ocultado por privacidade.*

### Inventário de usuários e grupos

![Inventário de usuários](./assets/users.png)

![Inventário de grupos](./assets/groups.png)

### Auditoria de permissões

![Identificação de permissões potencialmente excessivas](./assets/permissions.png)

### Tratamento de falhas

![Tratamento de caminho inexistente](./assets/error-handling.png)

## Tecnologias utilizadas

- Linux
- Bash
- GNU Coreutils
- WSL
- Git

## Requisitos

- Ambiente Linux.
- Interpretador Bash.
- Comandos básicos do GNU Coreutils.

O projeto foi desenvolvido e validado no Ubuntu 22.04 LTS, utilizando WSL 1 e Bash 5.1.

A execução com privilégios administrativos não é obrigatória, desde que o usuário possua acesso aos recursos consultados.

## Execução

A partir da raiz do projeto, execute:

```bash
bash auditor.sh
```

Durante a execução, informe o caminho do arquivo ou diretório que deseja analisar.

### Códigos de saída

| Código | Descrição |
| --- | --- |
| 0 | Execução concluída sem falhas detectadas |
| 1 | Uma ou mais etapas da auditoria falharam |

A presença de alertas não representa necessariamente uma falha operacional ou uma vulnerabilidade confirmada.

## Estrutura do projeto

```text
Linux-Access-Auditor/
├── assets/
│   ├── environment.png
│   ├── error-handling.png
│   ├── groups.png
│   ├── permissions.png
│   └── users.png
├── testes/
│   ├── group_teste.txt
│   ├── passwd_teste.txt
│   └── README.md
├── .gitignore
├── auditor.sh
├── LICENSE
└── README.md
```

## Testes e validação

Durante o desenvolvimento, foram realizados testes manuais envolvendo:

- Classificação de contas por UID.
- Identificação de grupos sensíveis.
- Diferentes combinações de permissões.
- Arquivos e diretórios com acesso restrito.
- Caminhos inexistentes e entradas vazias.
- Nomes de arquivos contendo espaços.
- Links simbólicos válidos e quebrados.
- Simulação de falhas em comandos de coleta.
- Execução com e sem privilégios de root.
- Validação de sintaxe e códigos de saída.

Os procedimentos e resultados esperados estão disponíveis na [documentação de testes](./testes/README.md).

## Limitações conhecidas

- O inventário considera apenas os registros locais de `/etc/passwd` e `/etc/group`.
- A classificação de usuários utiliza faixas convencionais de UID, que podem variar entre distribuições.
- O inventário de grupos não consolida os membros associados pelo GID primário.
- A auditoria de permissões analisa um único caminho por execução, sem busca recursiva.
- Não realiza análise de ACLs ou avaliação específica de permissões especiais.
- Os alertas são baseados em critérios predefinidos e não consideram integralmente o contexto de utilização dos recursos.
- O código de saída final não identifica individualmente quais etapas falharam.
- O tratamento de erros não contempla todos os possíveis problemas de leitura e validação dos dados.

## Conhecimentos desenvolvidos

- Fundamentos de administração Linux.
- Estrutura de usuários e grupos.
- Permissões e controle de acesso.
- Variáveis, funções e estruturas condicionais em Bash.
- Estruturas de repetição e processamento de arquivos.
- Redirecionamento e manipulação de strings.
- Códigos de saída e tratamento de falhas.
- Testes funcionais e documentação técnica.

## Status do projeto

Versão 1.0.0 — Desenvolvimento concluído.

Projeto de finalidade educacional, voltado à aplicação prática de fundamentos de Linux, infraestrutura e segurança da informação.

## Licença

Este projeto está licenciado sob a [Licença MIT](./LICENSE).
