SHELL := /bin/bash

TF := terraform

init:
	@if [ -n "$(BACKEND)" ]; then \
		echo "Inicializando con backend $(BACKEND)"; \
		$(TF) init -backend-config=$(BACKEND); \
	else \
		echo "Inicializando sin backend-config (usar BACKEND=backend.hcl para remoto)"; \
		$(TF) init; \
	fi

fmt:
	$(TF) fmt -recursive

validate:
	$(TF) validate

plan:
	@if [ -z "$(ENV)" ]; then echo "Usa: make plan ENV=envs/dev.tfvars"; exit 1; fi
	$(TF) plan -var-file=$(ENV)

apply:
	@if [ -z "$(ENV)" ]; then echo "Usa: make apply ENV=envs/dev.tfvars"; exit 1; fi
	$(TF) apply -auto-approve -var-file=$(ENV)

destroy:
	@if [ -z "$(ENV)" ]; then echo "Usa: make destroy ENV=envs/dev.tfvars"; exit 1; fi
	$(TF) destroy -auto-approve -var-file=$(ENV)
