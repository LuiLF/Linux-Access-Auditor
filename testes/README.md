# Testes e validação

Este diretório contém dados de teste e instruções para reproduzir os cenários utilizados durante o desenvolvimento do Linux Access Auditor.

O objetivo é validar a coleta de informações, a classificação de usuários, a identificação de grupos sensíveis, a análise de permissões e o tratamento de falhas.

## Ambiente de testes

- Ubuntu 22.04 LTS
- WSL 1
- Bash 5.1

Todos os comandos abaixo devem ser executados a partir da raiz do projeto.

## 1. Validação de sintaxe

```bash
bash -n auditor.sh
echo $?
```

Resultado esperado: código de saída `0`.

## 2. Inventário de usuários e grupos

Os seguintes arquivos contêm registros fictícios para testar os critérios de classificação e identificação:

| Arquivo | Finalidade |
|---|---|
| `passwd_teste.txt` | Validar a classificação das contas por UID. |
| `group_teste.txt` | Validar a identificação de grupos sensíveis. |

Para utilizar esses arquivos, crie uma cópia temporária do auditor e substitua as referências a `/etc/passwd` e `/etc/group` pelos respectivos arquivos de teste.

Não modifique os arquivos originais do sistema.

### Classificação de usuários

| UID | Classificação esperada |
|---:|---|
| 0 | Conta com privilégios de root |
| 999 | Conta de sistema |
| 1000 | Faixa usual de usuários comuns |
| 59999 | Faixa usual de usuários comuns |
| 60000 | Conta não classificada |
| 65534 | Conta especial, normalmente nobody |

### Identificação de grupos

| Grupo | Alerta esperado |
|---|---|
| sudo | Elevação de privilégios |
| docker | Privilégios equivalentes ao root |
| adm | Acesso a logs do sistema |
| disk | Acesso direto a dispositivos de armazenamento |
| comum | Nenhum alerta específico |

## 3. Auditoria de permissões

### Preparação do laboratório

```bash
mkdir -p testes/permissoes/diretorio_publico

touch testes/permissoes/documento.txt
touch testes/permissoes/bloqueado.txt
touch "testes/permissoes/arquivo com espacos.txt"
touch "testes/permissoes/ arquivo teste "

chmod 000 testes/permissoes/bloqueado.txt
chmod 777 testes/permissoes/diretorio_publico
chmod 644 "testes/permissoes/arquivo com espacos.txt"
chmod 644 "testes/permissoes/ arquivo teste "

ln -s /etc/passwd testes/permissoes/link_teste
ln -s /caminho/inexistente testes/permissoes/link_quebrado
```

### Validação dos alertas

Altere as permissões do arquivo de teste conforme o cenário desejado:

```bash
chmod 644 testes/permissoes/documento.txt
bash auditor.sh
```

Informe o caminho `testes/permissoes/documento.txt` quando solicitado.

Repita o procedimento utilizando as permissões da tabela abaixo.

| Permissão | Resultado esperado |
|---|---|
| 644 | Nenhum alerta |
| 664 | Escrita concedida ao grupo |
| 646 | Escrita concedida a outros |
| 666 | Escrita concedida ao grupo e a outros |
| 755 | Nenhum alerta |
| 777 | Três alertas |
| 000 | Nenhum alerta, com exibição dos metadados |

## 4. Validação de caminhos

| Cenário | Resultado esperado |
|---|---|
| Caminho vazio | Mensagem de erro |
| Caminho inexistente | Mensagem de erro |
| Arquivo com espaços no nome | Coleta normal |
| Arquivo com espaços nas extremidades do nome | Coleta normal |
| Diretório | Coleta normal |
| Link simbólico válido | Metadados do objeto apontado |
| Link simbólico quebrado | Mensagem de erro |

Para testar nomes com espaços nas extremidades sem interferência da digitação manual:

```bash
printf '%s\n' 'testes/permissoes/ arquivo teste ' | bash auditor.sh
echo $?
```

## 5. Tratamento de falhas

É possível simular uma falha na coleta dos metadados sem modificar o sistema:

```bash
bash -c 'stat() { return 1; }; source ./auditor.sh'
echo $?
```

Informe um caminho existente quando solicitado.

Resultado esperado: mensagem de erro na consulta dos metadados e código de saída `1`.

Também é possível simular uma falha na identificação do ambiente:

```bash
bash -c 'whoami() { return 1; }; source ./auditor.sh'
echo $?
```

Resultado esperado: falha na identificação do ambiente, continuidade das demais etapas e código de saída final `1`.

## 6. Códigos de saída

| Código | Significado |
|---:|---|
| 0 | Auditoria executada com sucesso |
| 1 | Uma ou mais etapas da auditoria falharam |

A presença de alertas de segurança não representa necessariamente uma falha operacional.

## Observações

Os laboratórios de permissões não são versionados, pois o Git não preserva integralmente as permissões do sistema de arquivos Linux.

Os arquivos e diretórios podem ser recriados localmente seguindo as instruções deste documento.

Os testes possuem finalidade educacional e não representam uma avaliação completa da segurança de um sistema Linux.