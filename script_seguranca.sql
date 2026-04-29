USE nexusvendas;

-- =======================================================
-- 1. PROTEÇÃO DE DADOS SENSÍVEIS (CRIPTOGRAFIA DE SENHAS)
-- =======================================================
-- Tabela para gerir os acessos dos funcionários à aplicação
CREATE TABLE IF NOT EXISTS UsuarioSistema (
    ID_Usuario INT AUTO_INCREMENT PRIMARY KEY,
    Nome VARCHAR(100) NOT NULL,
    Login VARCHAR(50) UNIQUE NOT NULL,
    SenhaHash VARCHAR(255) NOT NULL, 
    Perfil VARCHAR(20) NOT NULL
);

-- Inserção de utilizadores com senhas protegidas por HASH SHA-256
-- A função SHA2() garante que nem o administrador consegue ler a senha original
INSERT INTO UsuarioSistema (Nome, Login, SenhaHash, Perfil) 
VALUES 
('Carlos Admin', 'carlos.admin', SHA2('admin123', 256), 'Administrador'),
('Ana Vendedora', 'ana.vendas', SHA2('venda123', 256), 'Vendedor');

-- =======================================================
-- 2. CRIAÇÃO DE VIEWS (RESTRIÇÃO DE VISIBILIDADE)
-- =======================================================
-- Criação de uma View para que o vendedor não veja o faturamento total (coluna Valor_Total)
CREATE OR REPLACE VIEW vw_vendas_basicas AS
SELECT ID_Venda, ID_Cliente, Data_Venda 
FROM Venda;

-- =======================================================
-- 3. AUDITORIA SIMPLES (LOG DE ALTERAÇÕES)
-- =======================================================
-- Tabela para registar quem alterou os preços dos serviços
CREATE TABLE IF NOT EXISTS Log_Auditoria_Preco (
    ID_Log INT AUTO_INCREMENT PRIMARY KEY,
    ID_Servico INT,
    Preco_Antigo DECIMAL(10,2),
    Preco_Novo DECIMAL(10,2),
    Usuario_MySQL VARCHAR(100),
    Data_Alteracao DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Gatilho (Trigger) que dispara automaticamente ao atualizar um preço
DELIMITER //
CREATE TRIGGER trg_auditoria_preco
AFTER UPDATE ON Servico
FOR EACH ROW
BEGIN
    IF OLD.Preco_Base <> NEW.Preco_Base THEN
        INSERT INTO Log_Auditoria_Preco (ID_Servico, Preco_Antigo, Preco_Novo, Usuario_MySQL)
        VALUES (OLD.ID_Servico, OLD.Preco_Base, NEW.Preco_Base, CURRENT_USER());
    END IF;
END; //
DELIMITER ;

-- =======================================================
-- 4. GESTÃO DE UTILIZADORES DO SGBD (DCL)
-- =======================================================

-- Elimina utilizadores se já existirem para evitar erros na execução
DROP USER IF EXISTS 'admin_nexus'@'localhost';
DROP USER IF EXISTS 'vendedor_nexus'@'localhost';

-- Criação dos utilizadores físicos no MySQL
CREATE USER 'admin_nexus'@'localhost' IDENTIFIED BY 'SenhaForteAdmin@2026';
CREATE USER 'vendedor_nexus'@'localhost' IDENTIFIED BY 'SenhaVendedor@123';

-- Atribuição de permissões (GRANT)
-- O Administrador tem controlo total sobre o esquema
GRANT ALL PRIVILEGES ON nexusvendas.* TO 'admin_nexus'@'localhost';

-- O Vendedor tem permissões granulares apenas para o necessário
GRANT SELECT, INSERT ON nexusvendas.Cliente TO 'vendedor_nexus'@'localhost';
GRANT SELECT, INSERT ON nexusvendas.Item_Venda TO 'vendedor_nexus'@'localhost';
GRANT SELECT ON nexusvendas.Servico TO 'vendedor_nexus'@'localhost';
GRANT SELECT, INSERT ON nexusvendas.vw_vendas_basicas TO 'vendedor_nexus'@'localhost';

-- Restrição explícita (REVOKE)
-- Garante que o vendedor nunca poderá eliminar clientes
REVOKE DELETE ON nexusvendas.Cliente FROM 'vendedor_nexus'@'localhost';

-- Atualiza a tabela de privilégios do MySQL
FLUSH PRIVILEGES;

-- =======================================================
-- 5. SCRIPTS DE TESTE (VALIDAÇÃO)
-- =======================================================

-- Teste de Auditoria: Altera um preço e verifica o log
-- UPDATE Servico SET Preco_Base = 980.00 WHERE ID_Servico = 1;
-- SELECT * FROM Log_Auditoria_Preco;

-- Teste de Criptografia: Verifica se as senhas estão ilegíveis
-- SELECT * FROM UsuarioSistema;