@echo off
setlocal

rem Local-only n8n launcher. Recent n8n versions do not support disabling
rem user management, so this keeps access on localhost and makes sessions long-lived.
set N8N_HOST=localhost
set N8N_LISTEN_ADDRESS=127.0.0.1
set N8N_PROTOCOL=http
set N8N_SECURE_COOKIE=false
set N8N_USER_MANAGEMENT_JWT_DURATION_HOURS=87600
set N8N_USER_MANAGEMENT_JWT_REFRESH_TIMEOUT_HOURS=0
set N8N_LOCAL_AUTH_BYPASS=true
set NODE_FUNCTION_ALLOW_BUILTIN=child_process

n8n start
