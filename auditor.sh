#!/bin/bash
#
# Linux Access Auditor
#
# Ferramenta educacional de inventário e auditoria básica
# de usuários, grupos e permissões em sistemas Linux.
#
# Realiza consultas e sinaliza permissões potencialmente
# excessivas, sem modificar as configurações do sistema.
#
# Códigos de saída:
#   0 - Auditoria executada com sucesso.
#   1 - Uma ou mais etapas da auditoria falharam.
#
# Identifica o ambiente e os privilégios do usuário responsável pela execução da auditoria.
identificar_ambiente() {

	echo "=== Identificação do ambiente ==="

	local usuario
	local maquina
	local diretorio
	local uid
	local gid

	usuario=$(whoami)
	if [[ "$?" != 0 ]]; then
		echo "Erro ao coletar dados do usuário."
		return 1
	fi
	maquina=$(hostname)
	if [[ "$?" != 0 ]]; then
		echo "Erro ao coletar dados da máquina."
		return 1
	fi
	diretorio=$(pwd)
	if [[ "$?" != 0 ]]; then
		echo "Erro ao coletar dados do diretório."
		return 1
	fi
	uid=$(id -u)
	if [[ "$?" != 0 ]]; then
		echo "Erro ao coletar o UID do usuário."
		return 1
	fi
	gid=$(id -g)
	if [[ "$?" != 0 ]]; then
		echo "Erro ao coletar o GID do usuário."
		return 1
	fi

	if [ "$uid" -eq 0 ]; then
		echo "Usuário root"
	else
		echo "Usuário não root"
	fi

	echo "Usuário atual: $usuario"
	echo "Hostname: $maquina"
	echo "Diretório atual: $diretorio"
	echo "UID: $uid"
	echo "GID: $gid"
}

# Inventaria as contas locais registradas em /etc/passwd.
inventariar_usuarios() {
	local nome senha uid gid gecos diretorio shell

	echo "=== Inventário de usuários ==="
	while IFS=: read -r nome senha uid gid gecos diretorio shell; do
		echo "Usuário: $nome"
		echo "UID: $uid"
		echo "GID: $gid"
		echo "Diretório: $diretorio"
		echo "Shell: $shell"

		# Classificação baseada em faixas convencionais de UID,
		# que podem variar entre distribuições Linux.
		if [ "$uid" -eq 0 ]; then
			echo "Classificação: Conta com privilégios de root"
		elif [ "$uid" -ge 1 ] && [ "$uid" -le 999 ]; then
			echo "Classificação: Conta de sistema"
		elif [ "$uid" -ge 1000 ] && [ "$uid" -le 59999 ]; then
			echo "Classificação: Faixa usual de usuários comuns"
		elif [ "$uid" -eq 65534 ]; then
			echo "Classificação: Conta especial, normalmente nobody"
		else
			echo "Classificação: Conta não classificada"
		fi
		echo

	done </etc/passwd
}

# Inventaria os grupos locais e sinaliza grupos sensíveis.
# A lista de membros explícitos não inclui necessariamente os usuários associados pelo GID primário.
inventariar_grupos() {
	local nome senha gid membros

	echo "=== Inventário de grupos ==="
	while IFS=: read -r nome senha gid membros; do
		echo "Grupo: $nome"
		echo "GID: $gid"
		echo "Membros explícitos: $membros"

		if [ "$nome" = "sudo" ]; then
			echo "Atenção: Pode permitir a elevação de privilégios."
		elif [ "$nome" = "docker" ]; then
			echo "Atenção: Pode conceder privilégios equivalentes ao root."
		elif [ "$nome" = "adm" ]; then
			echo "Atenção: Pode permitir acesso a logs do sistema."
		elif [ "$nome" = "disk" ]; then
			echo "Atenção: Pode permitir acesso direto a dispositivos de armazenamento."
		fi

		echo

	done </etc/group
}

# Consulta os metadados de um objeto e identifica permissões potencialmente excessivas.
auditar_permissoes() {
	local caminho permissao_octal permissao_simbolica permissao_grupo permissao_outros dados tipo proprietario grupo

	echo "=== Auditoria de permissões ==="
	IFS= read -r -p "Informe o caminho: " caminho

	if [ -z "$caminho" ]; then
		echo "Nenhum caminho foi fornecido."
		return 1
	fi

	if [ ! -e "$caminho" ]; then
		echo "Caminho não existe ou não está acessível."
		return 1
	fi

	# Centraliza a coleta em uma única consulta para evitar redundância e divergências entre os dados obtidos.
	dados=$(stat -L -c "%F:%U:%G:%a:%A" -- "$caminho")

	if [[ "$?" != 0 ]]; then
		echo "Erro ao consultar os metadados."
		return 1
	fi

	IFS=: read -r tipo proprietario grupo permissao_octal permissao_simbolica <<<"$dados"

	echo "Caminho: $caminho"
	echo "Tipo: $tipo"
	echo "Proprietário: $proprietario"
	echo "Grupo: $grupo"
	echo "Permissões octais: $permissao_octal"
	echo "Permissões simbólicas: $permissao_simbolica"

	# Separa as permissões do grupo e de outros, desconsiderando o caractere inicial de tipo do objeto.
	permissao_grupo="${permissao_simbolica:4:3}"
	permissao_outros="${permissao_simbolica:7:3}"

	# Os alertas indicam condições que merecem investigação, não necessariamente vulnerabilidades confirmadas.
	if [[ "$permissao_outros" == *w* ]]; then
		echo "AVISO: Permissão de escrita concedida a outros."
	fi

	if [[ "$permissao_grupo" == *w* ]]; then
		echo "AVISO: Permissão de escrita concedida ao grupo."
	fi

	if [[ "$permissao_octal" = 777 ]]; then
		echo "AVISO: Todas as categorias possuem permissões totais."
	fi
}

echo "=== Linux Access Auditor ==="
echo

# Preserva a ocorrência de falhas sem interromper a execução das demais etapas da auditoria.
status_geral=0

identificar_ambiente
if [[ "$?" != 0 ]]; then
	status_geral=1
fi
echo
inventariar_usuarios
if [[ "$?" != 0 ]]; then
	status_geral=1
fi
inventariar_grupos
if [[ "$?" != 0 ]]; then
	status_geral=1
fi
echo
auditar_permissoes
if [[ "$?" != 0 ]]; then
	status_geral=1
fi

if [ "$status_geral" -eq 1 ]; then
	echo "Uma ou mais etapas da auditoria falharam."
fi
exit "$status_geral"
