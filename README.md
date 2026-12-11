# Cave Miner

Cave Miner on Godotilla rakennettava 2D-luolaseikkailu Androidille. Miner Joe etsii reittiä pimeässä kaivoksessa, poraa maa-ainesta, väistää vihollisia ja käyttää rajallista dynamiittia. Kymmenen käsin suunniteltua kenttää muodostavat asteittain vaikeutuvan kokonaisuuden.

## Pelaaminen

- Poraa kulkureittiä liikkumalla ruskeaa maa-ainesta kohti. Kalliota ei voi porata eikä räjäyttää.
- Tutki luolaa otsalampun valossa. Maa ja kallio peittävät näkyvyyden.
- Väistä vihollisia tai käytä dynamiittia. Räjähdys voi vahingoittaa myös Joeta.
- Kerää sydämiä ja dynamiittia, etsi avain ja kulje lukitusta ovesta seuraavaan kenttään.
- Avatut ja läpäistyt kentät tallentuvat paikallisesti. Kenttävalinnasta voi aloittaa avatun kentän alusta.

## Käynnistys tietokoneella

1. Asenna [Godot Engine 4.7.2](https://godotengine.org/download/archive/) (tavallinen GDScript-versio).
2. Avaa Godotin Project Managerissa tämä projekti valitsemalla `project.godot`.
3. Käynnistä projekti **F5**-näppäimellä tai **Run Project** -painikkeella. Päävalikosta **Play** aloittaa pelin ja **Level Selection** avaa kenttävalinnan.

Projektin renderöintitila on **Compatibility**. Godotissa **F6 / Run Current Scene** käynnistää avoinna olevan kohtauksen suoraan.

## Ohjaimet

| Toiminto | Näppäimistö | Kosketusohjaus |
| --- | --- | --- |
| Liiku ja poraa | Nuolinäppäimet | Virtuaalinen joystick |
| Heitä dynamiitti | `T` | Throw |
| Aseta dynamiitti | `P` | Place |
| Tauota peli | Menu-painike hiirellä | Menu |

Poraus käynnistyy automaattisesti, kun Joe liikkuu maa-ainesta kohti. Kosketusohjausta voi kokeilla tietokoneella hiirellä. Taukovalikosta voi jatkaa peliä, käynnistää kentän uudelleen tai siirtyä kenttävalintaan.

## Tekniikka ja testit

Peli käyttää Godot 4.7.2:ta ja GDScriptiä. Automaattiset pelimekaniikan testit ovat `tests/`-kansiossa. Yksittäisen testin voi ajaa projektikansiosta komennolla:

```powershell
godot --headless --path . --script res://tests/smoke_levels.gd
```

Jos `godot` ei ole komentopolussa, käytä Godot-ohjelman koko polkua.

Pelisuunnitelma on [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md) ja ajantasainen kehitystilanne [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md).

## Lisenssi

Tekijänoikeus © 2026 Ron Gustafsson.

- Lähdekoodi, Godot-projektitiedostot, testit ja dokumentaatio: [PolyForm Noncommercial License 1.0.0](LICENSE-CODE.md).
- Ron Gustafssonin omistama alkuperäinen grafiikka ja ääni: [Creative Commons Attribution-NonCommercial 4.0 International (CC BY-NC 4.0)](LICENSE-ASSETS.md).

Lisenssit sallivat ei-kaupallisen käytön, muokkaamisen ja jakamisen ehtojensa mukaisesti. Tekijä ja soveltuva lisenssi on mainittava; kaupalliseen käyttöön tarvitaan erillinen lupa Ron Gustafssonilta. Mahdollisiin ulkopuolisiin materiaaleihin sovelletaan niiden omia lisenssejä.
