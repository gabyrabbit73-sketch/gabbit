# Gabbit - Supabase Setup Script
# Run this after creating the project in Supabase

# BEFORE RUNNING: Replace YOUR_TOKEN with your actual Supabase access token
# Get it from: https://supabase.com/dashboard/account/tokens

$env:SUPABASE_ACCESS_TOKEN = "YOUR_TOKEN"
$PROJECT_REF = "vpkompcmywehzzlgxoyu"

# Apply schema
supabase db push --project-ref $PROJECT_REF