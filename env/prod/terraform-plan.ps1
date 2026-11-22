$initCheck = Read-Host -Prompt "Do you need to initialise terraform for you're local environment? y/n"

if ($initCheck -in @("y", "yes")) {
    
    Write-Host "Initialising Production Terraform environment..." -ForegroundColor Green
    terraform init -backend-config="env/prod/backend.hcl" -reconfigure

} elseif ($initCheck -in @("n", "no")) {

    Write-Host "Skipping Terraform initialise" -ForegroundColor Green

} else {
    Write-Host "Incorrect input has been entered" -ForegroundColor Red
    exit
}

terraform plan -var-file="env/prod/prod.tfvars" -out tf.plan

Write-Host "========================================================================================================" -ForegroundColor Yellow
Write-Host "WARNING: This plan is for the production environment. Only apply if you want to deploy this to prodction" -ForegroundColor Yellow
Write-Host "========================================================================================================" -ForegroundColor Yellow