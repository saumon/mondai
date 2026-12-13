# Polices

Mondai sert ses polices lui-même : aucune page ne charge de ressource depuis un service tiers. Chaque fichier est un sous-ensemble (`woff2`) de la police d'origine, réduit aux caractères dont l'application a besoin : l'alphabet latin et les accents français, ou les seuls idéogrammes décoratifs.

| Fichier | Police d'origine | Usage |
|---|---|---|
| `zen-kaku-gothic-new-regular.woff2`, `-bold.woff2`, `-black.woff2` | [Zen Kaku Gothic New](https://github.com/google/fonts/tree/main/ofl/zenkakugothicnew) 400, 700, 900 | tout le texte |
| `yuji-syuku-decor.woff2` | [Yuji Syuku](https://github.com/google/fonts/tree/main/ofl/yujisyuku) | idéogrammes décoratifs |
| `reggae-one-latin.woff2` | [Reggae One](https://github.com/google/fonts/tree/main/ofl/reggaeone) | le nom « Mondai » et les titres des pages |

Les trois polices sont sous licence SIL Open Font License 1.1 (`OFL-*.txt`), qui autorise ces sous-ensembles.

## Caractères des idéogrammes décoratifs

Chaque caractère de la clé `fr.decor` de `config/locales/fr.yml` doit figurer dans cette liste : un test le vérifie. Pour ajouter un idéogramme, ajoutez-le ici et dans `fr.yml`, puis régénérez `yuji-syuku-decor.woff2`.

```decor-characters
問題一二三四五六七八九十百賛否印匿名署名受理上新私消済0123456789.
```

## Régénérer les fichiers

Depuis un dossier temporaire, hors du projet :

```sh
python3 -m venv venv && ./venv/bin/pip install fonttools brotli
B=https://raw.githubusercontent.com/google/fonts/main/ofl
curl -sfLO $B/zenkakugothicnew/ZenKakuGothicNew-{Regular,Bold,Black}.ttf
curl -sfLO $B/yujisyuku/YujiSyuku-Regular.ttf
curl -sfLO $B/reggaeone/ReggaeOne-Regular.ttf

LATIN="U+0020-007E,U+00A0-00FF,U+0152-0153,U+0178,U+2009,U+2013-2014,U+2018-201F,U+2022,U+2026,U+202F,U+20AC,U+2212"
for w in Regular Bold Black; do
  ./venv/bin/pyftsubset ZenKakuGothicNew-$w.ttf --unicodes="$LATIN" --layout-features='kern,liga' \
    --flavor=woff2 --output-file=zen-kaku-gothic-new-$(echo $w | tr A-Z a-z).woff2
done
./venv/bin/pyftsubset ReggaeOne-Regular.ttf --unicodes="$LATIN" --layout-features='kern' \
  --flavor=woff2 --output-file=reggae-one-latin.woff2
./venv/bin/pyftsubset YujiSyuku-Regular.ttf --text="<caractères ci-dessus>" --layout-features='*' \
  --flavor=woff2 --output-file=yuji-syuku-decor.woff2
```

Copiez ensuite les fichiers `.woff2` dans ce dossier.
