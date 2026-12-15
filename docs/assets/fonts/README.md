# Polices de la landing page

La landing page sert ses polices elle-même : aucune ressource ne vient d'un service tiers. Ce sont les polices de l'application (`app/assets/fonts/`), avec un sous-ensemble d'idéogrammes propre à la landing.

| Fichier | Police d'origine | Usage |
|---|---|---|
| `zen-kaku-gothic-new-regular.woff2`, `-bold.woff2`, `-black.woff2` | [Zen Kaku Gothic New](https://github.com/google/fonts/tree/main/ofl/zenkakugothicnew) 400, 700, 900 | tout le texte (copies de `app/assets/fonts/`) |
| `reggae-one-latin.woff2` | [Reggae One](https://github.com/google/fonts/tree/main/ofl/reggaeone) | le nom « Mondai » et les titres (copie de `app/assets/fonts/`) |
| `yuji-syuku-landing.woff2` | [Yuji Syuku](https://github.com/google/fonts/tree/main/ofl/yujisyuku) | idéogrammes décoratifs de la landing |

Les trois polices sont sous licence SIL Open Font License 1.1 (`OFL-*.txt`), qui autorise ces sous-ensembles.

Le texte de la landing doit se limiter aux caractères du sous-ensemble latin décrit dans `app/assets/fonts/README.md` : l'alphabet latin, les accents français et la ponctuation typographique française.

## Caractères des idéogrammes décoratifs

Chaque idéogramme utilisé dans `docs/index.html` doit figurer dans cette liste. Pour en ajouter un, ajoutez-le ici, puis régénérez `yuji-syuku-landing.woff2`.

```decor-characters
問題改善現場行灯見える化宝一二三賛否匿名受理上印話
```

## Régénérer le sous-ensemble

Depuis un dossier temporaire, hors du projet :

```sh
python3 -m venv venv && ./venv/bin/pip install fonttools brotli
curl -sfLO https://raw.githubusercontent.com/google/fonts/main/ofl/yujisyuku/YujiSyuku-Regular.ttf
./venv/bin/pyftsubset YujiSyuku-Regular.ttf --text="<caractères ci-dessus>" --layout-features='*' \
  --flavor=woff2 --output-file=yuji-syuku-landing.woff2
```

Copiez ensuite le fichier `.woff2` dans ce dossier.
