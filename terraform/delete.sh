#!/bin/bash

terraform fmt

if ! terraform validate; then
    echo "Error occured while terraform validate"
    exit 1
fi

if [[ $(terraform plan -destroy -out=tfplan.out 2>&1 >/dev/tty) ]]; then 
    echo "Error occured while terraform"
else
    echo "Terraform destroy plan created successfully"
fi

if [[ -f "tfplan.out" ]]; then 
    if terraform apply tfplan.out; then
        echo "Terraform destroy completed successfully"
        rm tfplan.out

    else
        echo "Error occurred while applying terraform destroy plan"
    fi
else
    echo "Error occured tfplan.out file not found"
fi
