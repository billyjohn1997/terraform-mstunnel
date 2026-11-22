$initCheck = Read-Host -Prompt "Do you need to initialise terraform for you're local environment? y/n"

if ($initCheck -in @("y", "yes")) {
    
    Write-Host "Initialising DEV Terraform environment..." -ForegroundColor Green
    terraform init -backend-config="env/dev/backend.hcl" -reconfigure

} elseif ($initCheck -in @("n", "no")) {

    Write-Host "Skipping Terraform initialise" -ForegroundColor Green

} else {
    Write-Host "Incorrect input has been entered" -ForegroundColor Red
    exit
}

terraform plan -var-file="env/dev/dev.tfvars" -out tf.plan

Write-Host "==================================================" -ForegroundColor Blue
Write-Host "This plan has been created for the DEV environment" -ForegroundColor Blue
Write-Host "==================================================" -ForegroundColor Blue