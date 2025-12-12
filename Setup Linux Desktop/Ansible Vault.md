
View secrets
`ansible-vault decrypt ./ansible/secrets.yml --vault-password-file ./ansible/vault_password --output -`

Edit vault
`ansible-vault edit ./ansible/secrets.yml --vault-password-file ./ansible/vault_password`

Use playbook

```bash
ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook ./ansible/docker-host.yml \
  -i ./ansible/inventory/homelab \
  --vault-password-file ./ansible/vault_password \
  -e "@./ansible/secrets.yml" \
  -e "{restore: false, backup: false}"
```
