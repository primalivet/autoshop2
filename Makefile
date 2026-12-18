.PHONY: check actionlint

check: actionlint

actionlint:
	actionlint
	actionlint examples/*.yml
