TF ?= terraform
export CHECKPOINT_DISABLE := 1
export TF_IN_AUTOMATION := 1

.PHONY: test demo
test:
	$(TF) fmt -recursive -check
	$(TF) init -backend=false -input=false
	$(TF) validate
	$(TF) test

demo:
	$(TF) -chdir=examples/regional init -backend=false -input=false
	$(TF) -chdir=examples/regional plan -input=false -refresh=false
