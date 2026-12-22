#!/bin/bash

terraform fmt

if ! terraform validate; then
    echo "Error occured while terraform validate"
    exit 1
fi

if ! terraform plan -out=tfplan.out; then 
    echo "Error occured while creating terraform plan"
    exit 1
else
    echo "Terraform plan created successfully"
fi

if [[ -f "tfplan.out" ]]; then 
    if terraform apply tfplan.out; then
        echo "Terraform apply completed successfully"
        rm tfplan.out

        aws eks update-kubeconfig --name "$(terraform output -raw cluster_name)" --region us-east-1
        echo "Kubeconfig updated successfully"
        echo "Terraform apply completed successfully"
    else
        echo "Error occurred while applying terraform plan"
    fi
else
    echo "Error occured tfplan.out file not found"
fi

