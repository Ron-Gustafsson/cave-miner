# Cave Miner – pelisuunnitelma

Tämä on v1.1-suunnitelman pelivaatimusten ainoa ylläpidettävä kooste. Ronin 11.12.2026 hyväksymä laajennus korvaa aiemman viiden kentän tavoitteen ja jakaa toteutuksen viiteen vaiheeseen. Tavoite: offline toimiva, omalle Android-puhelimelle asennettava kymmenen käsin suunnitellun kentän yksinpeli ja portfolioesittely. Toteutusvaiheet ja eteneminen ovat tiedostossa `PROJECT_STATUS.md`.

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

Älä muuta näitä ilman Ronin hyväksyntää. Kenttien alustavat nimet, mitat, vihollismäärät ja muut tasapainoarvot eivät ole lukittuja.

## Kokemus ja maailma

- Tutki pimeää kaivosta → poraa kulkuväylä → kohtaa viholliset → taistele tai väistä → löydä avain → löydä ovi → siirry seuraavaan kenttään. Tutkiminen, harkinta ja resurssien käyttö palkitaan.
- Joe suunnitellaan vaiheessa 4.1 ulkoasultaan kokonaan uudelleen. Säilytä nykyinen toimiva koko ja mittasuhde suhteessa ruutuihin ja kameranäkymään; korosta hahmon selkeää siluettia ja suurta kädessä pidettävää poraa. Keltainen kypärä, toimiva otsalamppu, työhaalarit, raskaat saappaat, liioitellut mittasuhteet ja persoonalliset ilmeet kuuluvat hahmoon. Animaatiot: Idle, Move, Drill, Throw, Place, Hurt, Death, Victory.
- Liike neljään pääsuuntaan ilman painovoimaa ja hyppyä. Maailma koostuu TileMapLayer- ja TileSet-ruuduista. Ruskea Dirt poistuu poraamalla kyseiseksi pelikerraksi; harmaa Rock ei poraannu, läpäise eikä räjähdä; Empty on kuljettava tila; Background on koriste ilman törmäystä. Ulkoreuna on Rockia.
- Maaston muutoksen on päivitettävä samassa kokonaisuudessa grafiikka, törmäys, valoesteet ja vihollisten reitinhaku.

## Poraus ja näkyvyys

- Erillistä porauspainiketta ei ole. Liike avoimessa käytävässä on normaali; kohti Dirt-ruutua liikkuminen käynnistää porauksen ja hidastaa tai pysäyttää liikkeen. Valmis ruutu poistuu, jolloin liike jatkuu automaattisesti. Liikkeen lopettaminen keskeyttää porauksen. Rock pysäyttää. Pora ei vahingoita vihollisia. Käytä animaatiota, ääntä ja maa-aineshiukkasia; säädä porauskesto Resource-asetuksesta.
- Kenttä on oletuksena pimeä. Joen otsalamppu valaisee eteenpäin ja pieni perusvalo ympärillä. Dirt ja Rock estävät valoa; viholliset, avaimet, sydämet ja ovet eivät näy seinien läpi. Poraus avaa näkyvyyden, räjähdys valaisee hetkeksi. Käyttöliittymä pysyy luettavana.
- 2D-valo (CanvasModulate, PointLight2D, LightOccluder2D) tuottaa pimeän ulkoasun ja varjot. Erillinen näkyvyyslogiikka tarvittaessa päättää, mitkä peliesineet todella ovat havaittavissa; valon piirtäminen yksin ei riitä seinän takaisten kohteiden piilottamiseen. Optimoi Androidille.

## Viholliset, dynamiitti ja elämät

- Vähintään Cave Rat: yksinkertainen tilakone (Idle, Patrol, Chase, Hurt, Dead). Vihollinen kulkee vain avoimissa käytävissä; AStarGrid2D:n reitti päivittyy porauksen ja räjähdysten jälkeen. Kosketus aiheuttaa pelaajalle vahinkoa. Mutant Mole ja Cave Bat ovat myöhempiä ideoita.
- Dynamiitti on pääase. Viisi kappaletta kunkin kentän alussa; lisäkappaleita voidaan sijoittaa kerättäväksi. Throw heittää osoitettuun suuntaan, Place jättää nykyiseen sijaintiin. Molemmissa on näkyvä ajastin, viive ja räjähdys. Räjähdys vahingoittaa vihollista ja Joea, poistaa Dirt-ruutuja mutta ei Rockia; Rock katkaisee vaikutuksen. Mukana efekti, ääni ja hetkellinen valo. Yksi räjähdys vahingoittaa samaa kohdetta korkeintaan kerran. Heitto ei läpäise seiniä, varasto ei mene negatiiviseksi. Arvot säädettäviä.
- Kolme aloituselämää. Punainen sydän palauttaa yhden elämän. Vahingosta menetetään elämä, kamera tärähtää, värinä käy jos käytössä ja tuettu, ääni ja Hurt-efekti toistuvat ja väliaikainen haavoittumattomuus alkaa. Nollassa Death-animaatio, pelitoiminnot pysähtyvät ja Game Over tarjoaa kentän uudelleenyrityksen tai päävalikon.

## Eteneminen, käyttöliittymä ja tallennus

- Jokaisessa kentässä yksi avain ja yksi aluksi lukittu uloskäynti. Avaimen kerännyt Joe päättää kentän ovella; seuraava kenttä avautuu ja eteneminen tallennetaan. Kymmenennen jälkeen Game Complete. Avaimelle ja ovelle on päästävä ilman pakollista dynamiittia.
- Vaaka-asento; vasemmalla virtuaalinen joystick, oikealla Throw ja Place, lisäksi Pause. Monikosketus sallii liikkeen ja toiminnon yhtä aikaa. Kehityksessä myös näppäimistö. Näytä sydämet, dynamiitti, avain ja kentän numero. Skaalaa eri kokoihin ja kuvasuhteisiin sekä huomioi turvalliset alueet.
- Näkymät: Main Menu, Level Selection, Gameplay, Pause Menu, Settings, Game Over, Level Complete ja Game Complete. Settings avautuu pää- ja taukovalikosta: Master Volume, Sound Effects, Ambient Sounds (oletus 100 %), Vibration ja Camera Shake (oletus päällä) sekä Reset Settings. Musiikkia ei ole suunniteltu.
- Paikalliset, validoidut ja turvallisesti kirjoitetut version sisältävät JSON-tallenteet ovat erilliset kenttien etenemiselle (`progress.json`) ja asetuksille (`settings.json`). Puuttuva tai vioittunut tallenne ei saa rikkoa peliä. Nykyisten kahden kentän tallenteiden eteneminen säilytetään, kun kenttäluettelo kasvaa kymmeneen. Kesken olevan kentän maasto ei tallennu. Sovelluksen siirtyessä taustalle peli taukoaa, eikä ajastin tai vihollinen jatka siellä.

## Kentät ja säädettävät lähtöarvot

Kymmenen kenttää suunnitellaan käsin datasta. Uuden kentän lisääminen ei vaadi muutoksia perusjärjestelmiin. Validoi maasto ja vähintään alun, avaimen ja oven saavutettavuus. Ei satunnaiskenttiä. Kentät 1–2 ovat jo pelattavat koekentät; 3–10 suunnitellaan ja hiotaan erikseen vaiheessa 4.3. Vaikeus kasvaa asteittain reittien, vihollisten ja resurssivalintojen kautta; jokaisessa kentässä on selkeä oma painopiste. Tarkat ratkaisut päätetään pelitesteissä.

| Nro ja alustava nimi | Alustava koko | Vihollisia | Opittava asia |
| --- | --- | ---: | --- |
| 01 The First Dig | 16 × 12 | 0 | liike, poraus, lamppu |
| 02 Something in the Dark | 20 × 16 | 2 | vihollinen ja dynamiitti |
| 03 The Lost Key | 24 × 20 | 4 | laajempi sokkelo, eri reittejä |
| 04 Deep Trouble | 28 × 24 | 6 | ahtaat käytävät ja resurssit |
| 05 The Forgotten Mine | 32 × 28 | 8 | kaikkien mekaniikkojen yhdistelmä |
| 06–10 | päätetään kenttäkohtaisesti | päätetään kenttäkohtaisesti | asteittain vaikeutuvat, toisistaan erottuvat haasteet |

Taulukon vanhat nimet, mitat ja vihollismäärät ovat alustavia, eivät lukittuja kenttäsuunnitelmia. Vaikeustavoite kasvaa asteittain kentästä 1 kenttään 10 ilman äkillisiä hyppyjä. Varsinainen kenttäsuunnittelu tarkentuu pelitestissä. Seuraavat lähtöarvot kuuluvat keskitettyihin Godot Resource -asetuksiin ja ovat säädettävissä ilman koodimuutosta.

| Asetus | Lähtöarvo |
| --- | ---: |
| Ruutu | 64 × 64 px |
| Joen nopeus | 3 ruutua/s |
| Poraus | 0,4 s/ruutu |
| Vihollisen nopeus | 2 ruutua/s |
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

Ei moninpeliä, käyttäjähallintaa, backendiä, pilveä, mainoksia, ostoksia, satunnaiskenttiä, editoria, uusia maailmoja/vihollisia, bosseja, päivityksiä, erikoisräjähteitä, jalokiviä, pisteitä, tähtiä, saavutuksia, lokalisointia eikä iOS:ää. Ei kauppajulkaisua tai AAB-pakettia. Tarkista olennaiset liikkeen, porauksen, seinien, samanaikaisen maastopäivityksen, räjähdyksen, vahinkojen, etenemisen, tallennuksen, tauon, kosketuksen ja kymmenen kentän läpipelin riskit. Fyysinen Android-laite ja APK testataan vaiheessa 5; 60 kuvaa/s on tavoite, toteutunut tulos ja laite kirjataan.
