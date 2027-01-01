# Cave Miner – kartan rakentaminen

Muokkaa maastoa `layout`-riveillä ja siirrä pelihahmoja, esineitä sekä koristeita niiden omilla koordinaateilla. Jos siirrät avaimen jo avoimeen ruutuun, riittää että muutat `key_cell`-arvoa.

| Tiedosto | Käyttö |
| --- | --- |
| [level_01.tres](../resources/level_01.tres) | The First Dig. Selkeä esimerkki, jossa jokainen karttarivi on omalla tekstirivillään. |
| [level_02.tres](../resources/level_02.tres) | Something in the Dark. [Luonnoksen 02B](maps/level_02_map_v2_revised.png) jälkeen avain siirrettiin ruutuun (36, 16) ja alareunaan avattiin yhteys paluukäytävään. Ajantasainen kartta on kenttätiedostossa. |
| [level_03.tres](../resources/level_03.tres) | The Wrong Turn. [Karttaluonnos 01](maps/level_03_map.png) ja tiedoston lopussa ohjeet rottapesän aukkojen ja rottien muokkaamiseen. |
| [level_04.tres](../resources/level_04.tres) | Trapped Below. [Karttaluonnos 01](maps/level_04_map.png). Tiedoston lopussa on ohjeet rottaparien, pakoseinien ja avainkuilun kamerarajauksen muokkaamiseen. |
| [LEVEL_DESIGN.md](LEVEL_DESIGN.md) | Kenttien tavoitteet, tunnelma ja vaikeustason eteneminen. |

## 1. Karttamerkit

`layout = PackedStringArray(...)` sisältää kartan rivit ylhäältä alas. Jokainen lainausmerkkipari rajaa yhden karttarivin. Yksi merkki lainausmerkkien sisällä vastaa yhtä ruutua.

| Merkki | Maasto | Vaikutus peliin |
| :---: | --- | --- |
| `#` | Kiinteä kallio | Estää liikkumisen ja näkyvyyden. Pora ja dynamiitti eivät avaa reittiä. |
| `D` | Porattava maa | Estää liikkumisen ja näkyvyyden, kunnes Joe poraa tai räjäyttää ruudun auki. Käytä isoa D-kirjainta. |
| `.` | Avoin tila | Joe ja rotat voivat kulkea ruudun läpi. Otsalampun valo pääsee etenemään. |

Muita merkkejä ei hyväksytä. Myös välilyönti lainausmerkkien sisällä on virhe. Avaimelle, ovelle tai rotalle ei ole omaa karttamerkkiä.

**Sama yhdeksän ruudun käytävä kolmella tavalla**

| Karttarivi | Mitä pelaaja voi tehdä? |
| --- | --- |
| `#..DDD..#` | Porata kolmen maaruudun läpi. |
| `#.......#` | Kulkea suoraan läpi. |
| `#..D#D..#` | Porata kallioon asti. Jätä kiertotie ylemmälle tai alemmalle riville, jos toiselle puolelle pitää päästä. |

## 2. Koordinaattien lukeminen

`Vector2i(x, y)` ilmaisee ruudun sijainnin kokonaislukuina. Vasen yläkulma on `(0, 0)`. Sarake `x` kasvaa oikealle ja rivi `y` alaspäin. Laskeminen alkaa molemmissa nollasta.

| Kenttä | Leveys × korkeus | X | Y |
| --- | --- | --- | --- |
| 1 | 35 × 24 ruutua | 0–34 | 0–23 |
| 2 | 39 × 25 ruutua | 0–38 | 0–24 |
| 3 | 43 × 27 ruutua | 0–42 | 0–26 |

Peli laskee leveyden ensimmäisen merkkijonon pituudesta ja korkeuden merkkijonojen määrästä. Tiedoston rivinumerot eivät vastaa kartan Y-koordinaatteja.

### Esimerkki kentän 1 avaimesta

`key_cell = Vector2i(11, 16)` tarkoittaa 17. karttarivin 12. merkkiä. Etsi ensin rivi Y = 16. Laske sitten merkit vasemmalta alkaen ensimmäisestä `#`-merkistä. Lainausmerkit ja pilkut jäävät laskennan ulkopuolelle.

```text
X kymmenet  00000000001111111111222222222233333
X ykköset   01234567890123456789012345678901234
Y = 16      ###DDDD####..##########DD#DDDD#DD##
```

Lue saman sarakkeen kaksi numeroa päällekkäin. Kaksi ykköstä tarkoittaa saraketta 11. Numerorivit ovat lukuapu, joten jätä ne pois karttatiedostosta.

| Ruutu | Merkki | Sijainti |
| --- | :---: | --- |
| `(10, 16)` | `#` | Syvennyksen vasen kallioseinä |
| `(11, 16)` | `.` | Avain syvennyksessä |
| `(12, 16)` | `.` | Pystykuilu |
| `(13, 16)` | `#` | Kuilun oikea kallioseinä |

**Jos haluat siirtää avaimen yhden ruudun vasemmalle**, muuta ensin kohdassa `(10, 16)` oleva `#` pisteeksi. Jätä vanha avainruutu avoimeksi, jotta kuilusta pääsee uudelle paikalle.

```text
Ennen   ###DDDD####..##########DD#DDDD#DD##
Jälkeen ###DDDD###...##########DD#DDDD#DD##
```

Vaihda sitten avaimen sijainniksi `key_cell = Vector2i(10, 16)`. Molemmat rivit ovat edelleen 35 merkkiä pitkiä. Jos muutat vain koordinaatin, avain päätyy kallioon ja peli hylkää kentän.

## 3. Kenttätiedoston rakenne

Alla on kokonainen pieni harjoituskartta. Joe lähtee vasemmalta ylhäältä. Avain on vasemmalla alhaalla ja ovi oikealla ylhäällä. Keskirivin kallio pakottaa kiertämään oikean reunan aukon kautta. Palaa avaimen kanssa samaa käytävää pitkin ovelle.

```ini
[gd_resource type="Resource" script_class="CaveLevel" load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/cave_level.gd" id="1_script"]

[resource]
resource_name = "Harjoituskartta"
script = ExtResource("1_script")
layout = PackedStringArray(
"#########",
"#..DDD..#",
"#######.#",
"#..DD...#",
"#########"
)
spawn_cell = Vector2i(1, 1)
key_cell = Vector2i(1, 3)
exit_cell = Vector2i(7, 1)
```

- Säilytä tiedoston alku ja viittaus `cave_level.gd`-skriptiin, kun muokkaat nykyistä kenttää. `resource_name` antaa kentälle nimen.
- Erota karttarivit pilkulla. Viimeisen rivin jälkeen sulje taulukko sulkumerkillä `)`.
- Kirjoita omat kommentit lainausmerkkien ulkopuolelle omille riveilleen. Aloita kommenttirivi puolipisteellä `;`.
- Jos kokeilet harjoituskarttaa, käytä erillistä tiedostoa. Vanhan kentän koristeet ja esineet voivat jäädä pienemmän kartan ulkopuolelle.

## 4. Hahmot, ovi ja kerättävät

Yksittäiselle kohteelle annetaan yksi `Vector2i`. Usean kohteen paikat luetellaan muodossa `Array[Vector2i]([...])`. Valinnaisen listan voi jättää kokonaan pois, jolloin kyseisiä kohteita ei synny.

| Asetus | Merkitys |
| --- | --- |
| `spawn_cell` | Joen aloitusruutu |
| `key_cell` | Avaimen paikka |
| `exit_cell` | Lukitun oven paikka |
| `rat_cells` | Rottien aloitusruudut listan järjestyksessä |
| `heart_cells` | Kerättävien sydänten paikat |
| `dynamite_cells` | Kerättävien dynamiittien paikat |

Kaikki taulukon kohteet tarvitsevat oman avoimen ruudun. Samaa paikkaa ei voi käyttää kahdesti edes saman listan sisällä.

**Esimerkki kentästä 2**

```ini
rat_cells = Array[Vector2i]([Vector2i(29, 11)])
heart_cells = Array[Vector2i]([Vector2i(16, 13)])
dynamite_cells = Array[Vector2i]([Vector2i(34, 12)])
```

Rotta partioi aluksi ruutujen (29, 11) ja (30, 11) välillä. Kallio ruudussa (31, 11) lyhentää tavallisen kahden ruudun partion yhteen ruutuun. Jahdin jälkeen partioalue vaihtuu. Jos haluat kokeilla toista rottaa alimmassa käytävässä, korvaa kentän ainoa `rat_cells`-asetus seuraavalla rivillä.

```ini
rat_cells = Array[Vector2i]([Vector2i(29, 11), Vector2i(26, 22)])
```

Rottien järjestys vaikuttaa taktiikkaan. Ensimmäinen ja kolmas jahtaavat suoraan. Toinen ja neljäs pyrkivät kiertämään. Jos poistat listan ensimmäisen rotan, kaikkien jäljelle jäävien taktiikat vaihtuvat. Jos haluat vain siirtää rottaa, muuta sen koordinaattia samalla paikalla listassa.

## 5. Tukipuut ja juuret

Koristeet piirretään taustalle. Ne eivät estä liikkumista. Kentän 1 kaksi tukikehikkoa määritellään näin.

```ini
timber_cells = Array[Vector2i]([Vector2i(10, 9), Vector2i(10, 19)])
```

Yksi koordinaatti merkitsee palkin vasemman pään alla olevaa avointa ruutua. Kehikko jatkuu yhden ruudun oikealle. Tarkista ensimmäisen kehikon kohdalla seuraavat ruudut.

| Tarkistus | Vasen pylväs | Oikea pylväs |
| --- | --- | --- |
| Katon on oltava kalliota `#` | `(10, 8)` | `(11, 8)` |
| Palkin kohdalla on oltava avointa `.` | `(10, 9)` | `(11, 9)` |
| Ensimmäinen kallio alaspäin määrää pylvään jalustan | `(10, 12)` | `(11, 12)` |

Kummankin pylvään kohdalla on oltava vähintään kaksi ruutua korkeutta ennen pohjakalliota. Pylväät voivat olla eripituisia. Porattava maa voi peittää pylvään alaosan. Kun maa poistetaan, jalusta jää edelleen kallion varaan.

`root_cells` määrittää juurten paikat. Esimerkiksi `root_cells = Array[Vector2i]([Vector2i(2, 2), Vector2i(4, 2)])` piirtää kaksi juuristoa. Valitse avoin ruutu katon alta. Peli tarkistaa juurilta vain ruudun avoimuuden.

## 6. Kartan rakentaminen ja testaaminen

### Pakoreitin mitoitus

1. Merkitse kohta, jossa pelaaja kuulee rotan, ensimmäinen näköyhteys ja viimeinen paikka vaihtaa suuntaa. Tarkista nämä otsalampun rajatussa valossa.
2. Kokeile ensin 1–3 porattavaa ruutua. Laske rotan etenemä porauksen aikana kertomalla ruutujen määrä porausajalla ja jahtinopeudella. Käytä [pelisääntöjen](GAME_DESIGN.md) arvoja. Lisää varaa reaktiolle, kääntymiselle, ruutujen väliselle liikkeelle ja osumaetäisyydelle.
3. Mittaa etumatka avointa kulkureittiä pitkin. Sijoita kallio niin, että kulma katkaisee näkyvyyden ja seuraava haara mahdollistaa harhautuksen. Tarkista, voiko kiertävä rotta ehtiä seuraavaan risteykseen.
4. Kokeile reittiä ilman valmistelua ja osittain poratulla seinällä. Testaa myös väärä poraus, kaikki avatut oikotiet ja lyhin reitti avaimen kautta ovelle. Kirjaa ohitetut pulmat. Varmista, että ainakin yksi ratkaisu onnistuu yhdellä elämällä ilman dynamiittia tavallisissa kentissä.

### Kartan työvaiheet

1. **Piirrä ulkoreuna.** Käytä jokaisella rivillä samaa leveyttä. Täytä ylin ja alin rivi kalliolla ja aloita sekä päätä jokainen muu rivi merkillä `#`.
2. **Suunnittele reitti.** Merkitse aloitus, avain ja ovi pisteillä. Rakenna niiden välille porattava reitti ja rajaa oikoteitä kalliolla. Varmista, että reitti jatkuu myös mutkissa.
3. **Aseta koordinaatit.** Lisää hahmot ja esineet. Jos lisäät sarakkeen keskelle karttaa, siirrä sen oikealla puolella olevien kohteiden X-arvoja yhdellä. Uusi rivi siirtää alapuolisten kohteiden Y-arvoja vastaavasti.
4. **Lisää maamerkit.** Tarkista tukien katto ja jalustat. Mieti, tunnistaako pelaaja risteyksen myös palatessaan vastakkaisesta suunnasta.
5. **Tallenna ja käynnistä peli uudelleen.** Kokeile pääreittiä ilman dynamiittia. Ohita avain tarkoituksella, käy lukitulla ovella ja etsi paluureitti. Tarkista avaimen näkyvyys eri suunnista ja kokeile myös lyhintä oikotietä.
6. **Tarkista vaikutukset.** Jos siirrät kohteita tai vaihdat kartan kokoa, tarkista myös [kenttätestin](../tests/smoke_levels.gd) oletukset. Testi käyttää tiettyjä koordinaatteja ja näkyvyysehtoja. Kahden rotan taktiikoita ja kolmen lisäpanoksen keräämistä testataan [erillisellä koekartalla](../tests/fixtures/mechanics.tres).

Uusi `.tres`-tiedosto tulee pelin kenttäjärjestykseen, kun se lisätään [kenttäluettelon](../scripts/cave_level_catalog.gd) `LEVELS`-listaan. Nykyisen kartan muokkaaminen ei vaadi luettelon muuttamista.

### Jos kartta ei lataudu

Jos Godot ilmoittaa `Invalid level data: 0`, ensimmäinen kenttä ei läpäissyt [CaveLevel.is_valid()](../scripts/cave_level.gd) -tarkistusta. Numero on kentän indeksi, joten `1` tarkoittaa toista kenttää.

| Oire | Tarkista ensin |
| --- | --- |
| Godot ei saa tiedostoa luettua | Lainausmerkit, pilkut, sulkeet ja skriptin tiedostopolku. |
| Kenttä hylätään rivin muokkauksen jälkeen | Rivien yhtä suuri pituus, sallitut merkit ja yhtenäinen kallion ulkoreuna. Rakenteen vähimmäiskoko on 3 × 3. |
| Kenttä hylätään kohteen siirron jälkeen | Kohde on rajojen sisällä pisteen päällä, paikat eivät mene päällekkäin ja tukipuiden ehdot täyttyvät. |
| Reitti näyttää avoimelta, mutta tarkistus epäonnistuu | Tarkistus etenee vain ylös, alas, vasemmalle ja oikealle. Kulmittain koskettavat ruudut eivät muodosta reittiä. |
| Kenttä latautuu, mutta sydäntä ei saa tai rotta jää loukkuun | Tarkista yhteys pelialueeseen itse. Peli tarkistaa saavutettavuuden aloituksesta avaimelle, ovelle ja jokaiselle dynamiitille. Sydämet ja rotat jäävät tämän tarkistuksen ulkopuolelle. |

Saavutettavuuden tarkistus hyväksyy sekä avoimet että porattavat ruudut. Se ei arvioi otsalampun suuntaa, vihollisten vaarallisuutta tai sitä, löytääkö pelaaja reitin. Nämä asiat selviävät pelaamalla.
