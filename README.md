# SuperSkills

Colecao comercial de skills profissionais para agentes de IA.

## Pacotes disponiveis

Cada arquivo `.zip` contem uma skill pronta para distribucao. Os pacotes usam a estrutura:

```text
<nome-da-skill>/
└── SKILL.md
```

O repositorio nao instala nem executa skills automaticamente. Valide e revise os pacotes antes de distribui-los ou publica-los.

## Uso

1. Selecione o ZIP correspondente ao dominio desejado.
2. Importe o conteudo seguindo o formato de skills do ambiente de execucao.
3. Confirme nome e gatilho descritos no frontmatter antes da ativacao.
4. Para revisoes em lote, execute:

```powershell
.\Validate-Skills.ps1
```

## Qualidade de distribuicao

- Nome do ZIP, pasta interna e frontmatter devem coincidir.
- Cada pacote deve conter exatamente um `SKILL.md`.
- A descricao deve explicar resultado e situacoes de uso.
- Referencias internas devem apontar para arquivos presentes no pacote.
- Nenhum segredo, credencial ou dado privado deve ser incluido.
- Alteracoes devem ser validadas antes de substituir uma versao publicada.

## Processo de release

1. Atualizar o conteudo em `SKILL.md` e eventuais arquivos auxiliares.
2. Reconstruir o ZIP usando o nome da skill como pasta raiz.
3. Atualizar `skills-manifest.json` e a versao do pacote.
4. Executar `Validate-Skills.ps1`.
5. Publicar somente apos a validacao retornar sucesso.
