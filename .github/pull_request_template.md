## O que muda e por quê



## Checklist

- [ ] Base correta: `dev` (ou `main`, se for release ou hotfix)
- [ ] Testes criados ou atualizados, e build local passando
- [ ] Banco local (Drift): schema não mudou, ou há migração e `schemaVersion` foi incrementado
- [ ] Variáveis novas: não há, ou estão no `.env.example` e nos ambientes
- [ ] Nenhum segredo ou dado pessoal no código

## Impacto em produção

<!-- Risco, passos manuais no deploy e como reverter. "Nenhum" se não houver. -->
