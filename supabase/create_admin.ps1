# Create Admin User
# Run this AFTER you have executed the schema.sql

# BEFORE RUNNING: Replace YOUR_TOKEN with your actual Supabase access token
$headers = @{
    "Authorization" = "Bearer YOUR_TOKEN"
    "apikey" = "YOUR_TOKEN"
    "Content-Type" = "application/json"
}

$body = @{
    "email" = "admin@gabbit.com"
    "password" = "Admin123!"
    "email_confirm" = $true
} | ConvertTo-Json -Compress

Invoke-RestMethod -Uri "https://api.supabase.com/v1/projects/vpkompcmywehzzlgxoyu/auth/admin/users" -Method Post -Headers $headers -Body ([System.Text.Encoding]::UTF8.GetBytes($body))