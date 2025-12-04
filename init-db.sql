-- Script de inicialización de bases de datos
-- Este script se ejecuta automáticamente al iniciar el contenedor de PostgreSQL

-- Crear base de datos para sucursales (si no existe)
SELECT 'CREATE DATABASE sucursales'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'sucursales')\gexec

-- Crear base de datos para inventario
SELECT 'CREATE DATABASE inventario'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'inventario')\gexec

-- Crear base de datos para chatbot
SELECT 'CREATE DATABASE chatbot'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'chatbot')\gexec
