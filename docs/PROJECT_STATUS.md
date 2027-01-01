# Cave Miner - tilanne 31.12.2026

- Vaihe 4.3. [Kenttä 4](../resources/level_04.tres) **Trapped Below** noudattaa [hyväksyttyä karttaa](maps/level_04_map.png). Ensimmäisen rottaparin voi ohittaa poraamalla tai kiertämällä. Avainkuilussa Joe voi valmistella pakoseinän ennen toisen parin kohtaamista. Kolme kenttää läpäissyt tallenne avaa kentän 4.
- Kosteassa luolassa on tiheämmät tippukivet ja useammin kuuluvia vesipisaroita. Risteyksessä (19, 34) kamera siirtyy yhden ruudun kuiluun päin, jotta avain mahtuu kuvaan otsalampun valossa.
- Godot 4.7.2 läpäisi kaikki 16 testiä. Seitsemässä automaattiajossa molemmat jahdit käynnistyivät ja Joe selvisi yhdellä aloituselämällä ilman osumia tai dynamiittia (162–172 s simuloitua peliaikaa). Lisäksi tarkistettiin tauko, Restart Level, Retry sekä pelikuvat aloituksesta ja avainkuilusta.

- Vaihe 4.3. [Kentän 2](../resources/level_02.tres) **Something in the Dark** ensimmäinen jahti jäi Ronin pelitestissä lyhyeksi. [Luonnoksen 02B](maps/level_02_map_v2_revised.png) jälkeen avain siirrettiin oikealle ruutuun (36, 16) ja alareunaan avattiin yhteys paluukäytävään. Ensimmäisen jahdin pakoseinä (25, 16) ja kiertotie säilyivät.
- Rotat tutkivat useita ruutuja ja palaavat tarvittaessa aiempaan risteykseen. Ne jäävät partioimaan etsintäalueelle. Uusi näköhavainto tyhjentää edellisen etsintäreitin.
- Godot 4.7.2 läpäisi kaikki 16 testiä. Kentän 2 kahdeksassa automaattiajossa sama rotta aloitti toisen jahdin avaimen haun jälkeen. Kaikki läpäisyt onnistuivat yhdellä aloituselämällä ilman dynamiittia (64–72 s simuloitua peliaikaa). Kentän 3 seitsemän testireittiä läpäistiin.

- Vaihe 4.3. Ronin ensimmäisessä kentän 3 pelitestissä vähäisempi poraaminen ja pakotien avaaminen jahdin aikana toimivat erityisen hyvin. Jatkossa tärkeät tilanteet yhdistävät reittejä ja pelaaja valitsee ratkaisun. [Kenttäsuunnitelma](LEVEL_DESIGN.md) ja [pakoreitin mitoitus](MAP_DESIGN.md) on päivitetty.
- Rotta seuraa viimeistä havaintoa ja etsii Joeta lähikäytävistä. Kiertäjä arvioi, ehtiikö se Joen eteen. Näköyhteyden menetettyään pari ei saa uutta sijaintia ilman havaintoa. [Pelitestin lähtöarvot](GAME_DESIGN.md) ovat käytössä kentissä 2 ja 3. Kartat säilyivät ennallaan.
- Godot 4.7.2 läpäisi 16 testiä. Neljä kentän 2 ja seitsemän kentän 3 reittiä ajettiin vanhalla tekoälyllä ja uudella kahdella nopeudella. Kentän 3 yläreitillä suoran rotan jahti ja etsintä kestivät yhteensä 3,22 s, 4,85 s (2 ruutua/s) ja 8,60 s (2,3 ruutua/s). Testireittien osumamäärät säilyivät. Dynamiitin oma vahinko testataan erillään rotan aiheuttamasta tilapäisestä suojasta.

- Vaihe 4.3. [Kenttä 3](../resources/level_03.tres) **The Wrong Turn** on toteutettu hyväksytyn [karttaluonnoksen 01](maps/level_03_map.png) mukaan. Yläreitti jättää sivustalta kiertävän rotan pesään. Oikotien avaaminen voi päästää sen paluukäytävään suoran jahtaajan pariksi.
- Jos molemmat aiemmat kentät on läpäisty vanhassa tallennuksessa, kenttä 3 avautuu automaattisesti. Kenttävalinta, siirtymät, tauko, uudelleenaloitus ja Retry tarkistettiin Godotissa.
- Kaikki 16 testiä läpäistiin Godotissa 4.7.2. Lisäksi seitsemän automaattista läpipeluuta onnistui ilman dynamiittia (46–68 s simuloitua peliaikaa). Yläreitti onnistui yhdellä elämällä ilman osumia. Suoraan molempien rottien ohi juostessa Joe menetti kaksi elämää.

- Kentän 2 aiempi versio perustui [karttaluonnokseen 01](maps/level_02_map.png).
- Godot 4.7.2 läpäisi kaikki 16 testiä. Erillisessä automaattiajossa Joe pääsi ovelle käyttämättä dynamiittia. Suora reitti kesti 69 s (yksi osuma), pilarin kierto 72 s, alakierto 86 s ja alakierto lisäpanoksen kautta 91 s (ei osumia). Alakierto onnistui yhdellä elämällä. Ajat ovat simuloitua peliaikaa. Aloitus, yläkäytävä, kohtaaminen, avain ja ovi tarkistettiin 1280 × 720 -kuvissa.
- Poraus päivittää maaston törmäykset ruutu kerrallaan. Näin ehjä seinä säilyttää näkösuojan myös poraushetkellä. Aiempi koekenttä säilyy vain [mekaniikkatesteissä](../tests/fixtures/mechanics.tres).

- Kenttä 1 **The First Dig** pohjautuu [karttaluonnokseen 02](maps/level_01_map_v2.png). Kartalla on 35 × 24 ruutua, juuria ja kaksi tukipuukehikkoa. Kenttävalinta näyttää nimen, kamera rajautuu kentän kokoon ja pelin opastetekstit on poistettu.
- Nykyisessä kartassa avain on yhden ruudun kuilusta vasemmalle ja näkyy kohdalla lähivalossa. Molemmat tukikehikot ovat kuilun vasemmalla puolella kiinteän katon alla. Pylväät ulottuvat kallioon myös saven poistamisen jälkeen. Porattavan maan määrä ja porausaika (0,4 s/ruutu) säilyivät.
- Godot 4.7.2 läpäisi kaikki 16 testiä. Erillisessä automaattiajossa Joe pääsi toiseen kenttään ilman dynamiittia neljää reittiä. Pääreitti kesti noin 61 s, oikean puolen oikaisu 49 s, varhainen oikaisu 26 s ja avaimen ohitus sekä paluu lukitulta ovelta 89 s. Ajat ovat simuloitua peliaikaa. Näkyvyys ja tukipuut tarkistettiin 1280 × 720 -kuvassa ennen poraamista ja sen jälkeen. Peli piirtää taustan ja maaston pintakuviot välimuistiin. Testissä porauksen aiheuttamat pitkät nykäykset poistuivat.

- Vaihe 4.2 toteutettu. Ron vahvisti tietokoneella testaamiensa asetusten toimivan. Vibration- ja Camera Shake -kytkimet näyttävät nyt tilan tekstillä, värillä ja asennolla. Koko rivi on painettavissa. Ulkoasu tarkistettiin 1280 × 720 -koossa ja testit `smoke_settings.gd` ja `smoke_menu.gd` läpäistiin. Värinä ja Android-viennin värinäoikeus tarkistetaan vaiheessa 5.
- Settings avautuu pää- ja taukovalikosta. Kolme ääniväylää säilyttävät hyväksytyn äänitasapainon oletusarvoilla. Asetukset tallentuvat versioituun `user://settings.json`-tiedostoon erillään etenemisestä. Vaiheen 4.2 alkuperäisessä testiajossa kaikki 16 testiä läpäistiin.

- Ron hyväksyi 28.12.2026 vaiheen 4.1 äänimaailman toistaiseksi ja siirsi muutokset kehityshaaraan GitHubissa. Vaihe 4.2 jatkuu samalla haaralla.

- Vaihe 4.1. Vesipisarat, putoavat kivet, ilmavirta ja kumahdukset kuuluvat aiemmin ja useammin lyhyissä kentissä. Rauhallisessa aloituksessa ensimmäinen pisara kuuluu 1,5–3,5 sekunnissa. Pidemmät hiljaiset jaksot kestävät 4–10 sekuntia. Äänenvoimakkuudet ja jahdin aikainen vaimennus säilyivät. Viisi testiä läpäistiin.

- Vaihe 4.1. Jahtaaja sähähtää vasta paljastuessaan otsalampun keilassa, kerran takaa-ajoa kohti. Yhtä aikaa paljastuvista rotista vain lähin sähähtää. Murinan tilalla kuuluu Joen sydämen syke, joka kiihtyy lähimmän jahtaajan tullessa alle neljän ruudun päähän ja rauhoittuu vaaran väistyessä. Kynsien rapina säilyi ennallaan. Kaikki 14 testiä läpäistiin. Äänten tasapaino odottaa Ronin pelitestiä.

- Ron hyväksyi jälkinäkyvyyden, kiiluvat silmät, kynsien rapinan ja suuntaäänet. Valossa nähdyn rotan hahmo hiipuu 2,5 sekunnissa. Takaa-ajajan punaiset silmät kirkastuvat kolmen ruudun sisällä. Seinä katkaisee näkyvyyden heti.

- Vaiheessa 4.1 luola sai sinertävän kerrostaustan, kiteet, tippukivet, juuret, harmaan liuskekallion ja ruskean savimaan. Poraus kasvattaa halkeamia. Otsalampun lämmin keila, lähivalo ja leijuva pöly korostavat pimeyttä. Seinät kätkevät rotat, oven ja kerättävät. Kaikki 13 testiä läpäisivät, myös uusi näkyvyystesti. Tunnelma, pintojen erottuvuus ja suorituskyky odottavat PC-pelitestiä.

- Tavallisessa vahingossa kuuluu lyhyt isku ja viimeisen elämän menetyksessä erillinen laskeva Game Over -ääni. Retry katkaisee toiston. Puheäänite on tallessa paikallisesti myöhempää kehittäjä-äänivalintaa varten. Äänitasot odottavat pelitestiä.

- Räjähdyksen palaute uudistettu: paineaalto, kerroksittaiset liekit, kipinät, savu ja hiipuva valo sekä uusi räjähdysääni. Vaikutusalueen reunoja rajataan seinien mukaan ja valo käyttää varjoja. Elämän menetys tuottaa Joen välähdyksen ja visuaalisen nytkähdyksen, ruudun reunapulssin, särkyvän sydämen ja uuden osumaäänen. Osumapalaute valmistuu myös Game Overissa; tavallinen tauko pysäyttää animaatiot. Kaikki 12 testiä läpäisevät, mukaan lukien laajennetut vahinko- ja dynamiittitestit (tauko, viimeisen elämän räjähdys, äänen jatkuminen ja efektien siivous). Äänien tasapaino, efektien luettavuus ja suorituskyky odottavat Godot-pelitestiä.

- Ovi uudistettu: lukitussa ovessa salpa ja riippulukko, avatussa avoin ovilehti, kulkuaukko ja vihreä opaste. Onnistunut poistuminen soittaa salvan, saranan ja lyhyen läpäisyäänen, joka jatkuu kentän vaihtuessa ja päätösvalikossa. Sydän sykkii, avain keinuu ja dynamiitti leijuu kevyesti Joen lähestyessä; kiilto tehostuu lähellä, seinä estää lähestymisreaktion. Animaatiot eivät muuta keräysalueita. Kaikki 12 testiä läpäisevät; täydennetyt kenttä- ja keräystestit tarkistavat äänen jatkuvuuden, seinän vaikutuksen ja keräysalueiden säilymisen. Ulkoasu ja äänen voimakkuus odottavat Ronin Godot-testiä.

- Cave Rat sai uhkaavan cartoon-ulkoasun: rosoinen turkki, lovelliset korvat, etuhampaat, kynnet ja liikkuva häntä. Ruskea suora takaa-ajaja ja harmaanvioletti kiertäjä erottuvat edelleen. Takaa-ajossa ilme kiristyy; askellus ja vartalon jousto seuraavat toteutunutta liikettä, levossa näkyy hengitys ja pieni korvien liike. Törmäykset ja tekoäly säilyvät ennallaan. Rotta-, ruuhka-, vahinko-, dynamiitti- ja kenttätestit läpäisevät. Ulkoasu, animaation tuntuma ja suorituskyky tarkistetaan Godotissa.

- Vaihe 4.1: poraus osuu nyt näkyvästi maa-ainekseen. Jatkuvat kivenmurut, pöly ja osumapulssi sijoitetaan poran törmäyskohtaan; ruudun valmistuessa sen keskeltä leviää lyhyt hajoamispurske. Keskeytetty poraus ei laukaise pursketta. Kaikki 12 automaattista testiä läpäisevät, mutta efektin näyttävyys ja suorituskyky odottavat Godot-pelitestiä.

- Vaihe 4.1 aloitettu: Miner Joen väliaikainen muotopiirto korvattiin uudella cartoon-hahmolla, jossa on selkeä kypärä ja otsalamppu, kasvot, haalarit, saappaat ja korostettu suunnattava pora. Kevyt liike- ja porausliike sekä porauksen maa-ainessirut näkyvät pelissä; liike, törmäys ja valo käyttävät edelleen samoja asetuksia. Ulkoasu, mittasuhteet ja luettavuus odottavat Ronin Godot-pelitestiä ennen muiden kuvien viimeistelyä. Kaikki 12 automaattista testiä läpäisevät.
- Toimiva vaihe 3 on Ronin julkaisemassa `origin/main`-haarassa. Visuaaliset muutokset tehdään Ronin luomassa `feature/phase-4-visuals`-haarassa. Ron tekee commitit ja pushaa hyväksytyt muutokset.

- Vaiheessa 4.1 Miner Joe suunnitellaan ulkoasultaan kokonaan uusiksi. Säilytä toimiva koko suhteessa kenttään ja korosta poraa; hahmon, animaatioiden ja muun peli-ilmeen ehdotukset arvioidaan Godotissa ennen laajaa käyttöönottoa.
- Git-pohjaversio on julkaistu GitHubissa; uusi grafiikka arvioidaan kehityshaarassa ennen yhdistämistä vakaaseen `main`-haaraan. Pelin `user://`-tallenne ei kuulu projektin versionhallintaan.
- README kuvaa tavoiteltua peliä, käynnistystä ja ohjaimia. PolyForm Noncommercial kattaa lähdekoodin, projektin ja dokumentaation; Ronin omistama grafiikka ja ääni on merkitty CC BY-NC 4.0 -ehdoin.

- Ron hyväksyi 11.12.2026 muutoksen: D-012 tarkoittaa nyt kymmentä käsin suunniteltua kenttää aiemman viiden sijaan. Vaihe 4 etenee järjestyksessä 4.1 ulkoasu ja palaute, 4.2 Settings ja asetusten tallennus, 4.3 kentät 1-10, 4.4 PC-viimeistely ja koko pelin läpipelu. Vaihe 5 on Android-testi, APK ja portfolio.

- Vaihe 3 valmis Ronin Godot-pelitestin perusteella: kaksi kenttää, tallentuva kenttävalinta, tauotus, Game Over ja Retry toimivat. Erillistä Level Complete -ruutua tai suoraa Game Over → päävalikko -painiketta ei tarvita nykyiseen pelisilmukkaan.

- Kenttävalinta näkyy myös taukovalikossa toisessa kentässä; painike sulkee kesken olevan pelikerran ja avaa tallennetun kenttävalinnan. Projektin käynnistyskohtaus on `main_menu.tscn`: Godotin F5 käynnistää päävalikosta, F6 käynnistää avoinna olevan kohtauksen suoraan. `smoke_menu.gd` tarkistaa käynnistysasetuksen ja painikkeen; `smoke_level_selection.gd` tarkistaa reitin taukovalikosta valintaan. Ron vahvisti toiminnan Godotissa.

## Vaihe 3: kenttien eteneminen 11.12.2026

- Avaimella avattu uloskäynti tallentaa läpäistyn kentän ja avaa seuraavan. Päävalikon Level Selection näyttää läpäistyt kentät ja estää lukittujen valinnan. Valittu kenttä alkaa alusta kolmella elämällä ja viidellä dynamiitilla.
- Paikallinen `user://progress.json` sisältää tallenneversion, avatut ja läpäistyt kentät. Kirjoitus tehdään väliaikaiseen tiedostoon ja siirretään vasta onnistuneen kirjoituksen jälkeen. Puuttuva tai vioittunut tallenne aloittaa turvallisesti ensimmäisestä kentästä. Kesken olevan kentän maasto tai poraus ei tallennu. Tallennusvirhe näytetään pelissä.
- Uudet `smoke_progress.gd` ja `smoke_level_selection.gd` tarkistavat tallennuksen, uudelleenlatauksen, vioittuneen tiedon, epäonnistuneen kirjoituksen, lukitut kentät ja uuden pelikerran alkuarvot. Kaikki 12 testiä läpäisevät. Ron vahvisti myös tallennuksen ja näkymien toiminnan Godotissa.

- TNT-pötkön piirto ja kellertävä hehku pienennetty hieman; kerättävä, heitetty ja paikalleen jätetty dynamiitti käyttävät nyt samaa TNT-ulkoasua. Ajastin näkyy käytetyn pötkön alla. Taukovalikon Restart Level aloittaa nykyisen kentän uudestaan 3 elämällä ja 5 dynamiitilla sekä palauttaa maaston, rotat ja esineet. Vahingosta soi erillinen matala osumaääni sekä rotan että oman räjähdyksen yhteydessä, myös Game Over -tilanteessa. `smoke_menu.gd`, `smoke_health.gd` ja `smoke_dynamite.gd` tarkistavat toiminnan; ulkoasu ja äänen voimakkuus vaativat pelitestin.

- Kerättävät dynamiitit ovat viistoja, TNT-tekstillä merkittyjä punaisia pötköjä, joissa on tumma pääty, kaartuva sytytyslanka ja pehmeä kellertävä hehku läpinäkyvällä taustalla. Dynamiitti, avain ja sydän soittavat saman keräysäänen. Värit, mittasuhteet ja äänen voimakkuus odottavat Godotissa käsin testausta.

- Toiseen koekenttään lisätty kolme kerättävää dynamiittia eri puolille kenttää: kukin antaa yhden kappaleen, joten kaikkien kerääminen nostaa alun viisi kahdeksaan. Kenttädata tarkistaa ruutujen erillisyyden ja saavutettavuuden; keräiltävät palautuvat kentän uudelleenaloituksessa. `smoke_pickups.gd` tarkistaa keräyksen, varaston, näytön ja nollauksen.

## Vaihe 3: elämät ja dynamiitti 11.12.2026

- Rottien kosketus vähentää yhden elämän, minkä jälkeen Joe vilkkuu ja saa 1,2 sekunnin suojan. Kolme aloituselämää näkyvät sydäminä; enimmäismäärä on viisi. Toisessa koekentässä punainen sydän palauttaa yhden elämän. Jäljellä olevat elämät siirtyvät seuraavaan kenttään. Nollassa Game Over pysäyttää pelin; Retry aloittaa saman kentän kolmella elämällä ja viidellä dynamiitilla.
- Throw (T) ja Place (P) käyttävät viiden kappaleen kenttäkohtaista varastoa. Heitetty dynamiitti pysähtyy kallioon. Näkyvän ajastimen jälkeen räjähdys aiheuttaa yhden vahingon Joelle, tappaa kantaman rotat, poistaa maa-ainesta, päivittää törmäyksen ja reitinhaun sekä näyttää hetkellisen valon ja tuottaa väliaikaisen äänen. Kallio pysyy paikallaan ja estää räjähdyksen vaikutuksen taakseen. Ajastuksen, kantaman ja heittonopeuden arvot ovat GameSettings-resurssissa.
- `smoke_health.gd` ja `smoke_dynamite.gd` testaavat vahingon, suojan, sydämen, maksimielämät, Game Overin, uudelleenyrityksen, varaston, heiton esteen, räjähdyksen ja kalliota vasten suojautumisen. Kaikki aiemmat seitsemän testiä toimivat. Godotissa pelituntuma, kosketuspainikkeet, grafiikan näkyvyys ja äänen voimakkuus vaativat vielä käsin testausta.

## Rottien ruuhkakorjaus 11.12.2026

- Rotat varaavat seuraavan kulkuruudun, ottavat muiden rottien ruudut huomioon reitinhaussa ja valitsevat eri takaa-ajokohteet. Sivustakiertäjä välttää Joen ruutua kiertoreittiä etsiessään. Estynyt partio odottaa; takaa-ajossa rotta hakee vapaan väistöruudun ja yrittää reittiä uudelleen. Reittisuunnittelun aloitus porrastuu suuremmissa ryhmissä.
- `smoke_rats.gd` ja uusi `stress_rats.gd` läpäisevät: partio, näkyvyys, poratun reitin avautuminen, erilliset taktiikat, kapean käytävän jonot, pystysuuntainen kohtaaminen, avoin takaa-ajo sekä kahdeksan rotan reagointi liikkuvaan Joeen. Stressitesti tarkistaa 300 fysiikkakehyksen ajan seinät, vähintään 35,5 pikselin eron, reittivarausten yksikäsitteisyyden ja etenemisen. Myös viisi muuta olemassa olevaa savutestiä läpäisevät.
- Godotissa käsin pelattava tuntuma, todellisen tulevan kentän ruuhkat ja laitteella mitattu suorituskyky ovat vielä tarkistamatta. Android-testit tehdään Ronin päätöksen mukaan myöhemmin.

## Valmis

- V1.1 luettu; D-001–D-012 ja pelivaatimukset koottu yhteen pelisuunnitelmaan.
- Vaihe 1: neljä tiivistä dokumenttia, projektipohja ja käynnistyvä aloituskohtaus. Godot 4.7.2:n tuonti ja käynnistys tarkistettu.
- Vaihe 2: näppäimistöliike ilman painovoimaa, kamera, koeluolan TileMapLayer-maasto, automaattinen poraus, pimeys, suunnattu otsalamppu, ruutujen valoesteet sekä erillisen kosketuksen joystick. Keskeytetyn porauksen eteneminen säilyy Ronin päätöksen mukaan. Päävalikon Play avaa koeluolan; poratessa näkyy väliaikainen etenemispalkki ja kuuluu porausääni. Joystickia voi kokeilla hiirellä tietokoneella. Ron vahvisti tietokoneella liikkeen, lampun, joystickin, valikon ja korjatun äänen toimiviksi.
- Vaihe 3: Menu pysäyttää kentän ja avaa Continue / New Game / Exit -valikon. Continue säilyttää maaston ja Joen tilanteen; New Game aloittaa ensimmäisen kentän alusta. Sovelluksen taustalle siirtyminen avaa tauon. Kahdessa väliaikaisessa, datasta ladattavassa kentässä on avain ja lukittu ovi; ensimmäinen ovi vie toiseen kenttään, toinen koekenttien päätösnäkymään. Maasto ja porausedistys nollautuvat kenttää vaihtaessa. Toisessa koekentässä on kaksi Cave Rat -vihollista: partio taukoineen, esteettömän lähietäisyyden takaa-ajo ja porauksen päivittämä reitinhaku. Rotat törmäävät toisiinsa; ruskea seuraa suoraan ja harmaanvioletti pyrkii Joen sivulle kiertoreittiä.

## Kesken ja seuraavaksi

- Ronin pelitestissä arvioitavana kentän 2 avaimen löydettävyys, toisen kohtaamisen ajoitus ja mahdollisuus harhauttaa rotta. Kentässä 3 arvioi myös kiertävän rotan toimintaa.
- Kentän 4 pelitestissä arvioi sydämen hakemisen riski, pakoseinän porausaika ja avainkuilun näkyvyys. Seuraava suunniteltava kenttä on 5 **The Rat King**. Kentän 10 jälkeen avautuu Game Complete.
- Vaihe 4.4 kattaa vaikeustason säädön, virhekorjaukset ja koko pelin läpipeluuta koskevat testit tietokoneella.
- Vaihe 5: vasta toimivan PC-version jälkeen Android-vienti, APK, testi omalla puhelimella sekä README:n ja portfolioesittelyn viimeistely.

## Esteet ja testit

- Godot 4.7.2: projektin tuonti ja pääkohtaus käynnistyvät. `smoke_rats.gd`, `smoke_levels.gd`, `smoke_menu.gd`, `smoke_movement.gd`, `smoke_drilling.gd` ja `smoke_joystick.gd` läpäisevät: eri taktiikoiden erilliset reitit, rottien vähintään 35,5 pikselin etäisyys pitkän yhteisen takaa-ajon aikana, partio ja pysähdys, kallion katkaisema näköyhteys, poratun reitin avautuminen sekä aiemmat kenttä-, tauko-, liike-, poraus- ja joystick-tarkistukset. Tuntuma odottaa Godotissa pelaamista. Eristetty testiympäristö estää Godotin käyttäjälokien ja editoriasetusten kirjoituksen; pelitestit toimivat.
- Näyttö- tai Android-laitetestiä ei ole tehty. Paikallisessa SDK:ssa on ADB 36.0.2, Platform 36 ja Build-Tools 36.1.0. Godotin ohjeen mukaiset Platform 35, Build-Tools 35.0.1, Command-line Tools, CMake 3.10.2.4988404, NDK 28.1.13356709 ja Godot 4.7.2:n export-mallit puuttuvat. Java 21 löytyi (ohje suosittelee 17:ää); Android-asennuksia tai koneen asetuksia ei muutettu.
- Elämien ja uudelleenyrityksen säännöt ratkaistu. Kenttien eteneminen ja asetukset tallennetaan paikallisesti; Android ja koko kymmenen kentän läpipelu odottavat myöhempää vaihetta.
