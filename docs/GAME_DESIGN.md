# Cave Miner – pelisuunnitelma

Tavoitteena on offline-tilassa toimiva, omalle Android-puhelimelle asennettava kymmenen käsin suunnitellun kentän yksinpeli ja portfolioesittely. Kenttien sisältö ja pomotaistelut kuvataan [kenttäsuunnitelmassa](LEVEL_DESIGN.md). Toteutusvaiheet ja eteneminen ovat [tilannekuvassa](PROJECT_STATUS.md).

## Lukitut päätökset

| ID | Osa-alue | Päätös |
| --- | --- | --- |
| D-001 | Nimi | Cave Miner |
| D-002 | Kohdealusta | Android |
| D-003 | Päähahmo | Miner Joe |
| D-004 | Pelityyli | 2D-sivunäkymä ilman painovoimaa |
| D-005 | Grafiikka | Moderni cartoon-grafiikka |
| D-006 | Poraus | Automaattinen liikuttaessa |
| D-007 | Näkyvyys | Otsalampun rajoittama |
| D-008 | Dynamiitti | Rajallinen, alussa 5 kpl |
| D-009 | Oma räjähdys | Vahingoittaa pelaajaa |
| D-010 | Aloituselämät | 3 |
| D-011 | Näytön suunta | Vaaka |
| D-012 | MVP | 10 käsin suunniteltua kenttää (Ronin muutos 11.12.2026) |

Älä muuta päätöksiä ilman Ronin hyväksyntää. Kenttien nimet ja tunnelmat on sovittu. Mitat, vihollismäärät ja tasapainoarvot tarkentuvat kenttäkohtaisesti.

## Kokemus ja maailma

- Tutki pimeää kaivosta → poraa kulkuväylä → kohtaa viholliset → taistele tai väistä → löydä avain → löydä ovi → siirry seuraavaan kenttään. Tutkiminen, harkinta ja resurssien käyttö palkitaan.
- Joe suunnitellaan vaiheessa 4.1 ulkoasultaan kokonaan uudelleen. Säilytä nykyinen toimiva koko ja mittasuhde suhteessa ruutuihin ja kameranäkymään; korosta hahmon selkeää siluettia ja suurta kädessä pidettävää poraa. Keltainen kypärä, toimiva otsalamppu, työhaalarit, raskaat saappaat, liioitellut mittasuhteet ja persoonalliset ilmeet kuuluvat hahmoon. Animaatiot: Idle, Move, Drill, Throw, Place, Hurt, Death, Victory.
- Liike neljään pääsuuntaan ilman painovoimaa ja hyppyä. Maailma koostuu TileMapLayer- ja TileSet-ruuduista. Ruskea Dirt poistuu poraamalla kyseiseksi pelikerraksi; harmaa Rock ei poraannu, läpäise eikä räjähdä; Empty on kuljettava tila; Background on koriste ilman törmäystä. Ulkoreuna on Rockia.
- Maaston muutoksen on päivitettävä samassa kokonaisuudessa grafiikka, törmäys, valoesteet ja vihollisten reitinhaku.

## Poraus ja näkyvyys

- Erillistä porauspainiketta ei ole. Liike avoimessa käytävässä on normaali; kohti Dirt-ruutua liikkuminen käynnistää porauksen ja hidastaa tai pysäyttää liikkeen. Valmis ruutu poistuu, jolloin liike jatkuu automaattisesti. Liikkeen lopettaminen keskeyttää porauksen. Rock pysäyttää. Pora ei tee vahinkoa. Pomotaisteluissa sillä voi tainnuttaa lähestyvän pomon. Käytä animaatiota, ääntä ja maa-aineshiukkasia; säädä porauskesto Resource-asetuksesta.
- Kenttä on oletuksena pimeä. Joen otsalamppu valaisee eteenpäin ja pieni perusvalo ympärillä. Dirt ja Rock estävät valoa; viholliset, avaimet, sydämet ja ovet eivät näy seinien läpi. Poraus avaa näkyvyyden, räjähdys valaisee hetkeksi. Käyttöliittymä pysyy luettavana.
- 2D-valo (CanvasModulate, PointLight2D, LightOccluder2D) tuottaa pimeän ulkoasun ja varjot. Erillinen näkyvyyslogiikka tarvittaessa päättää, mitkä peliesineet todella ovat havaittavissa; valon piirtäminen yksin ei riitä seinän takaisten kohteiden piilottamiseen. Optimoi Androidille.

## Viholliset, dynamiitti ja elämät

- Cave Rat ja Flanker Rat liikkuvat avoimissa käytävissä. Rottien tilakone ohjaa partiointia ja takaa-ajoa. AStarGrid2D:n reitit päivittyvät maaston muuttuessa. Kosketus aiheuttaa pelaajalle vahinkoa. Kenttäsuunnitelma määrittää myös lepakon, myyrän ja kahden pomon toiminnan.
- Rotta näkee enintään viiden ruudun päähän esteettömällä linjalla. Cave Rat seuraa lyhintä vapaata reittiä viimeiseen havaintoon. Kun rotta saavuttaa havaintopaikan tai jahtimuisti loppuu, se tutkii lähikäytäviä ensin Joen viimeisen havaitun liikesuunnan mukaan. Umpikujasta se voi palata kokeilemaan toista haaraa. Etsintäajan päättyessä rotta jää partioimaan etsintäalueelle. Uusi havainto käynnistää uuden jahdin.
- Flanker Rat voi käyttää enintään seitsemän ruudun päässä olevan parinsa näköhavaintoa. Jos kumpikaan ei näe Joeta, tieto sijainnista ei päivity. Kiertäjä vertaa kulkuaikoja havaittuun suuntaan seuraavaan risteykseen asti. Jos se ei ehdi eteen, se seuraa suoraan. Pysähtyneen Joen voi saartaa lyhyellä kierrolla.
- Dynamiitti on pääase. Viisi kappaletta kunkin kentän alussa; lisäkappaleita voidaan sijoittaa kerättäväksi. Throw heittää osoitettuun suuntaan, Place jättää nykyiseen sijaintiin. Molemmissa on näkyvä ajastin, viive ja räjähdys. Räjähdys vahingoittaa vihollista ja Joea, poistaa Dirt-ruutuja mutta ei Rockia; Rock katkaisee vaikutuksen. Mukana efekti, ääni ja hetkellinen valo. Yksi räjähdys vahingoittaa samaa kohdetta korkeintaan kerran. Heitto ei läpäise seiniä, varasto ei mene negatiiviseksi. Arvot säädettäviä.
- Kolme aloituselämää. Punainen sydän palauttaa yhden elämän. Vahingosta menetetään elämä, kamera tärähtää, värinä käy jos käytössä ja tuettu, ääni ja Hurt-efekti toistuvat ja väliaikainen haavoittumattomuus alkaa. Nollassa Death-animaatio, pelitoiminnot pysähtyvät ja Game Over tarjoaa kentän uudelleenyrityksen tai päävalikon.

## Eteneminen, käyttöliittymä ja tallennus

- Jokaisessa kentässä yksi avain ja yksi aluksi lukittu uloskäynti. Avaimen kerännyt Joe päättää kentän ovella; seuraava kenttä avautuu ja eteneminen tallennetaan. Kymmenennen jälkeen Game Complete. Tavalliset kentät voi läpäistä ilman dynamiittia. Kentissä 5 ja 10 avaimen saa tappamalla pomon dynamiitilla.
- Vaaka-asento; vasemmalla virtuaalinen joystick, oikealla Throw ja Place, lisäksi Pause. Monikosketus sallii liikkeen ja toiminnon yhtä aikaa. Kehityksessä myös näppäimistö. Näytä sydämet, dynamiitti, avain ja kentän numero. Skaalaa eri kokoihin ja kuvasuhteisiin sekä huomioi turvalliset alueet.
- Näkymät: Main Menu, Level Selection, Gameplay, Pause Menu, Settings, Game Over, Level Complete ja Game Complete. Settings avautuu pää- ja taukovalikosta: Master Volume, Sound Effects, Ambient Sounds (oletus 100 %), Vibration ja Camera Shake (oletus päällä) sekä Reset Settings. Musiikkia ei ole suunniteltu.
- Paikalliset, validoidut ja turvallisesti kirjoitetut version sisältävät JSON-tallenteet ovat erilliset kenttien etenemiselle (`progress.json`) ja asetuksille (`settings.json`). Puuttuva tai vioittunut tallenne ei saa rikkoa peliä. Nykyisten kahden kentän tallenteiden eteneminen säilytetään, kun kenttäluettelo kasvaa kymmeneen. Kesken olevan kentän maasto ei tallennu. Sovelluksen siirtyessä taustalle peli taukoaa, eikä ajastin tai vihollinen jatka siellä.

## Kentät ja säädettävät lähtöarvot

Kentät rakennetaan käsin kenttädatasta. Validoi maasto, aloituspaikka sekä avaimen ja oven saavutettavuus. Vaiheessa 4.3 molemmat koekentät korvataan. Etene [kenttäsuunnitelman](LEVEL_DESIGN.md) mukaisesti yksi kenttä kerrallaan.

Alla ovat alkuperäiset suunnitteluarvot. Tarkista pelitestien voimassa olevat asetukset tiedostosta [game_settings.tres](../resources/game_settings.tres).

| Asetus | Lähtöarvo |
| --- | ---: |
| Ruutu | 64 × 64 px |
| Joen nopeus | 3 ruutua/s |
| Poraus | 0,4 s/ruutu |
| Rotan partiointi / jahti | 2 / 2,3 ruutua/s |
| Jahtimuisti / paikallinen etsintä | enintään 3 s / 2 s |
| Otsalampun kantama / perusvalo | 5 / 2 ruutua |
| Aloituselämät / elämien ehdotettu maksimi | **3 lukittu** / 5 |
| Sydämen palautus / haavoittumattomuus | 1 elämä / 1,5 s |
| Kameran tärähdys | 0,3 s |
| Aloitusdynamiitit / sytytysaika | **5 lukittu** / 3 s |
| Heitto / räjähdyssäde / vahinko | 4 ruutua / 2 ruutua / 1 elämä |

## Tekniikka ja materiaalit

Godot 4.x Stable, tyypitetty GDScript, lähtökohtaisesti Compatibility Renderer. CharacterBody2D (Joe), TileMapLayer ja TileSet (maasto), RayCast2D (porauksen tunnistus), Area2D (kerättävät), Camera2D, CanvasModulate / PointLight2D / LightOccluder2D, AStarGrid2D, AnimatedSprite2D / AnimationPlayer, hiukkaset, AudioStreamPlayer(2D), Control / CanvasLayer. Erota pelaajan, maaston, taistelun, kenttien, käyttöliittymän ja tallennuksen vastuut. Huolehdi törmäyskerroksista, maskeista, pelitiloista, syötteistä ja uudelleenkäynnistyksen siivouksesta ilman tarpeetonta yleiskehystä. Omat tai asianmukaisesti lisensoidut materiaalit; ulkoisten alkuperä ja ehdot README:hen.

## Avoimet pelisäännöt – päätetään ennen riippuvien toimintojen viimeistelyä

- **Ratkaistu 11.12.2026 (Ron):** Jäljellä olevat elämät siirtyvät seuraavaan kenttään; enimmäismäärä on 5. Game Overin jälkeinen uudelleenyritys aloittaa saman kentän 3 elämällä ja 5 dynamiitilla.

Esitä lyhyet vaihtoehdot ennen riippuvan toiminnon viimeistelyä. Älä kirjaa ehdotuksia hyväksytyiksi.

**Ratkaistu 8.12.2026:** Keskeytetyn maa-ainesruudun porausedistys säilyy kentän ajan (Ronin valinta). Ruutu poistetaan vasta täyden porausajan jälkeen; ruudun grafiikka, törmäys ja valoeste päivittyvät samalla poistolla. Uudelleen aloitettu kenttä luo maaston ja etenemisen uudestaan.

## Rajaus ja laadunvarmistus

Ei moninpeliä, käyttäjähallintaa, backendiä, pilveä, mainoksia, ostoksia, satunnaiskenttiä, editoria, uusia maailmoja, kenttäsuunnitelman ulkopuolisia vihollisia, päivityksiä, erikoisräjähteitä, jalokiviä, pisteitä, tähtiä, saavutuksia, lokalisointia eikä iOS:ää. Ei kauppajulkaisua tai AAB-pakettia. Tarkista olennaiset liikkeen, porauksen, seinien, samanaikaisen maastopäivityksen, räjähdyksen, vahinkojen, etenemisen, tallennuksen, tauon, kosketuksen ja kymmenen kentän läpipelin riskit. Fyysinen Android-laite ja APK testataan vaiheessa 5; 60 kuvaa/s on tavoite, toteutunut tulos ja laite kirjataan.
