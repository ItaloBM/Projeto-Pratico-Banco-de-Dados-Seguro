# 🛡️ Projeto Prático: Banco de Dados Seguro - Nexus Vendas

Este repositório contém a segunda fase do projeto desenvolvido para a disciplina de **Administração de Banco de Dados** (Estudo Dirigido 02). O foco principal desta etapa é a implementação rigorosa de políticas de segurança, controlo de acessos (DCL), criptografia e auditoria num ambiente de base de dados relacional.

## 📋 Sobre o Projeto

O sistema **Nexus Vendas** foi expandido para garantir que as informações estratégicas e os dados sensíveis da agência de TI estejam protegidos contra acessos não autorizados, manipulações indevidas e potenciais fugas de informação. A arquitetura de segurança foi construída aplicando o princípio do privilégio mínimo (Least Privilege).

## 🛠️ Tecnologias e Ferramentas Utilizadas

* **SGBD:** MySQL 8.0+
* **Linguagem:** SQL (DCL, DDL e DML)
* **Execução e Testes:** DBeaver
* **Modelagem de Dados:** Draw.io / Mermaid

## 🔒 Mecanismos de Segurança Implementados

1. **Criptografia de Dados Sensíveis:** As palavras-passe dos funcionários não são armazenadas em texto limpo. Foi utilizada a função de hash `SHA2(senha, 256)` para garantir a proteção das credenciais.
2. **Controlo de Acessos (DCL - GRANT/REVOKE):**
   * Criação de utilizadores físicos distintos no SGBD (`admin_nexus` e `vendedor_nexus`).
   * **Administrador:** Acesso total (`ALL PRIVILEGES`).
   * **Vendedor:** Acesso estritamente restrito para operações diárias (`SELECT`, `INSERT`), com bloqueio explícito (`REVOKE`) para impedir a exclusão (`DELETE`) de registos críticos, como o cadastro de clientes.
3. **Ocultação de Dados (Views):** Criação da vista `vw_vendas_basicas` para permitir que o vendedor registe e consulte vendas sem ter acesso ao faturamento financeiro total da empresa.
4. **Auditoria (Triggers):** Implementação de um gatilho automático que regista numa tabela de *log* (`Log_Auditoria_Preco`) qualquer alteração feita no preço dos serviços, guardando o valor antigo, o valor novo, o utilizador e a data da modificação.

## 🗂️ Estrutura Atualizada do Banco de Dados

O modelo lógico evoluiu e agora conta com 6 tabelas principais:
* `Cliente`, `Servico`, `Venda`, `Item_Venda` (Tabelas Base)
* `UsuarioSistema` (Gestão de acessos e senhas encriptadas)
* `Log_Auditoria_Preco` (Registo de auditoria)

## 🚀 Como Executar

1. Clona este repositório:
   ```bash
   git clone [https://github.com/ItaloBM/Projeto-Pratico-Banco-de-Dados-Seguro.git]

## Autores:

* Italo Butinholi Mendes
* Gustavo Côrrea
* Vitório Ribeiro
* Lucas Nascif
* Mateus Cacilhas

Projeto académico desenvolvido para a disciplina de Administração de Banco de Dados.