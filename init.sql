CREATE DATABASE devopsdb;

CREATE USER devopsuser WITH PASSWORD 'Devops@12345';

GRANT ALL PRIVILEGES ON DATABASE devopsdb TO devopsuser;

\c devopsdb;

CREATE TABLE deployment_logs (
    id SERIAL PRIMARY KEY,
    service_name VARCHAR(100) NOT NULL,
    domain_name VARCHAR(200) NOT NULL,
    status VARCHAR(50) DEFAULT 'ACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO deployment_logs(service_name, domain_name) VALUES
('MAIN-WEBSITE', 'simran-devops.duckdns.org'),
('API-SERVICE', 'api-simran-devops.duckdns.org'),
('ADMIN-PANEL', 'admin-simran-devops.duckdns.org');
