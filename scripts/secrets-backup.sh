#!/bin/bash
#
# Verschlüsselt Zugangsdaten mit age und legt sie in iCloud Drive ab.
# Hier steht nur der öffentliche Schlüssel; der private liegt in 1Password
# ("Mac-Secrets age-Schlüssel (dotfiles)"). Zurückspielen: secrets-restore.sh

set -euo pipefail
umask 077

RECIPIENT="age1pq1jys9qfd6jjv83dxsyf33n6x04pupfsc9r26t9q3k4np3avg6ydegjgn6k7hrnvkggfjxuagt4z9pxgjph9p6f0x9hqd88kgpmpsujjtnv4vgkwzvslqvqmz8yln4ln3zdr5vxweyywhj5f2qsfc8xqq9cqpvgev8prrcuvjxyl2elz49qkf0c8e2lzeaa3zvtzzjzn0rhpqtvx48vfvg83nkzf53hhtn443rcud7qvl6aft26qkfv3z325enhfdaujwty56jm4z48tkrqth7vt7e09ec6enkdh2xr6r8kuw9c0ah72trjkgxv572kzjkfvcpz9sls3hwuzyyqzxua94edffjg3njg9zazju0zxuyxfzvp4nvwzqafd3d8emss7q8v8ym96mdc6xevcjud9n9wegz8xmu2mrcps0n8q58l95ael9qq0cvc7uwzghzufr2z7q2r9u8yqx4zcczj40nw8qdhppzp445mckqhc96syt8u6s4aug5qg2jh4mtdy9upsdmdjdse7aaeeztswu6qzkt2zt47pe6ld63navejfpvwyt5gna4zt8mc3j9x77qwuphykyywmxfvfeqhvwdwxj5y8v9n55qv69m42cey2tgzse9yln6857djcmmasssh9rmtdkg6vsxd6mg2eendg87ezapmtepde3utxql2mqqtgfrgekyzsa6l6vj23dtt9hjtsgmc5cvxl7pmwenn2umcwlez7l32qs6fpnrlmfuwkl5gjpddqr5wytempkxmxm34tp00pfw7xhmue2yn92zp7fskej3wgsp2wcz58z22rtrkmnh990dv6k7jxtnwqmwmmkpvxfun7f62qedceh8jcr5krqucagx35ftvefa7z26nynjx5uzwx54eldhwuye76rym3d0h6xxc5vfk7psp35tdgmkuqvwyacks5y5jyg4fvfznd8nhlqj7qmf8rj4tltprnv9cstetp9d733tg8tswqwqkgc80qqqxf9ndn5c6fqsw9tae8dwcqzklpnpmn9u8lwj4fg0fwdfx9zmhfmu8vpu7alr3gs7yu3r7kemu4d3fe2egtqc2g4fkt5nxxydp397awzccs75v84nxgqn576p73slqtrcjk4v5azhssqugqmgduv3zvpejcqvhxtz9ysd5a0ud29rt86cnzszvgdy93vk00z7epvegmcqnc6g369k9xunx4xwxdnlhwd63ef9ym9qyagg72dv6xq09ucjyv6t9r88c4z3ymyekjmelgg6mrag08rfz7khnyv2yect0763st55e2sys3vhx4wpkvzhk4dv9mahek7tzhp8m20pm5prepyrpts4nhwy2e3rpxf6xuqwmdcc4eame9npyrzlhs9gap6sdjm6fycnvpvdv5zgcw5lncdj752zaw5qxa0f0zgcypdnt7kzmvat8jlz06fkc7993s6d4rrn7lxgh5j3clt6fqafcm93efzsf628qx4j4y2w0xg7f2cqu2zpek7psau4vfncxxtvpzvx9x9zj5argcsmrsy850n3hztmkc30qx4u9gfj2j4d8yfyywx7jzjxusunmhnpf6hnkffx7u6mq6zm4s29k9ln9ms5st629sdjxasvxtp34lkyz88pje0yxg33utp0yy987zurkc90zy3fyrqh5j7t4nwx7ne6xkqlny49j49qaj2rwwtsqzukt26xngwlc7h8hz5j0nzqlrd3j66mx0s5n3heg6s7krsfjhympmngn2qdzmpn4zv0m0qyxy332986ke4rtwgpz6n0y2fyr00ke3cdced4nxw0pfyzw8zsur2c2733ypfqhsugaesd9yf03rw76cdhdzq50haltlmy92wx7mzd5hnktv9k0t5f9sstrrml86z5pc9jqcnphehvxw7nmaf8wysnyeur50c30jlxgmxvxckd2wmq"
DEST="${SECRETS_DIR:-$HOME/Library/Mobile Documents/com~apple~CloudDocs/Mac-Secrets}"

# Pfade relativ zum Home-Verzeichnis
FILES=(
    .ssh
    .aws
    .kube/config
    .netrc
    .npmrc
    .appstoreconnect
    .dotfiles-custom
    .config/zed/settings.json
)

command -v age >/dev/null || { echo "age fehlt: brew install age" >&2; exit 1; }

cd "$HOME"
found=()
for f in "${FILES[@]}"; do
    if [ -e "$f" ]; then found+=("$f"); else echo "übersprungen (nicht vorhanden): $f"; fi
done
[ ${#found[@]} -gt 0 ] || { echo "Nichts zu sichern." >&2; exit 1; }

mkdir -p "$DEST"
out="$DEST/secrets-$(date +%Y-%m-%d-%H%M%S).tar.gz.age"
# Erst fertig schreiben, dann umbenennen: nie ein halbes Backup
trap 'rm -f "$out.tmp"' EXIT
COPYFILE_DISABLE=1 tar czf - --exclude '.ssh/agent' --exclude '.aws/cli/cache' --exclude '.DS_Store' "${found[@]}" \
    | age -r "$RECIPIENT" -o "$out.tmp"
mv "$out.tmp" "$out"
echo "Gesichert: $out"
