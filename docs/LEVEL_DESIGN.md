# Cave Miner – kenttäsuunnitelma

Vaihe 4.3 · 30.12.2026 · [Pelin perussäännöt](GAME_DESIGN.md) · [Toteutuksen tilanne](PROJECT_STATUS.md)

**Pelaajan tärkein valinta on, minkä seinän hän avaa ja milloin.** Sama tunneli voi lyhentää matkaa avaimelle ja päästää rotan Joen paluureitille.

Koko pelin painotus on **40 % ongelmanratkaisua, 30 % tutkimista ja 30 % toimintaa**. Kenttien nimet, järjestys ja tunnelmat on sovittu. Molemmat koekentät korvataan kokonaan. Kentän koko, muoto, tarkat reitit ja vihollismäärät ratkaistaan kenttäkohtaisesti.

## Oppiminen ja vaikeustaso

- **Ei opastetekstejä, erillistä opetuskenttää eikä peliä keskeyttäviä ohjeita.** Ensimmäinen kohtaaminen antaa tilaa kokeilla. Pelaaja saa palautteen liikkeestä, valosta, äänestä ja ympäristön muutoksista.
- Aloitus on turvallinen myös yhdellä jäljellä olevalla elämällä. Vaikeus kasvaa kentästä toiseen reittivalintojen, vihollisten yhteistoiminnan ja resurssien käytön kautta. Pelkkä kartan tai vihollismäärän kasvattaminen ei riitä.
- Tavoiteaika tarkoittaa ensimmäistä onnistunutta läpipeluuta. Kentissä **1–3** tavoite on **1–2 min**, kentissä **4–7** **3–5 min** ja kentissä **8–10** **5–8 min** kenttää kohti. Pelissä ei ole aikarajaa.

## Kymmenen kenttää

| Kenttä | Pelaajan tehtävä ja reittivalinta | Ympäristö ja tunnelma |
| --- | --- | --- |
| **1. The First Dig** | Lukittu ovi näkyy alussa. Avaimelle on porattava, ja kallio pakottaa vaihtamaan suuntaa. Paluuseen löytyy lyhyempi porattava reitti. Ei vihollisia. | Kaivoksen yläosat, juuret ja vanhat tukipuut. Otsalamppu paljastaa oven ja ensimmäisen porauskohdan. |
| **2. Something in the Dark** | Yksi Cave Rat kuuluu ennen kuin se näkyy. Ensimmäisen paon jälkeen Joe hakee avaimen oikealta. Sama rotta voi yllättää uudelleen paluumatkalla. Ensimmäinen sydän ja kerättävä lisädynamiitti. | Yläosien tukipuut ja juuret jatkuvat. Pimeästä kuuluva rapina ennakoi vaaraa. |
| **3. The Wrong Turn** | Suora ja sivustalta kiertävä rotta. Avaimelle on useita reittejä. Oikotien avaaminen voi vapauttaa eristetyn rotan paluumatkalle. | Syvä sinertävä luola, kosteat pinnat, vesipisarat ja tippukivet. |
| **4. Trapped Below** | Ahtaat risteykset altistavat kahdelta suunnalta tuleville rotille. Valmistele pakoreitti tai ota riski hakeaksesi sydämen sivukäytävästä. | Kapeat, kosteat luolastot, tiheät tippukivet ja kaikuva pisarointi. |
| **5. The Rat King** | Kerää varusteita ennen kohtaamista. Houkuttele Rat King hyökkäämään, väistä kallion suojaan ja ajoita räjäytys. Pomo pudottaa avaimen. | Rottakuninkaan pesä, luita, raapimisjälkiä ja pesämateriaalia. |
| **6. No Way Back** | Ovi löytyy läheltä alkua, avain syvältä kaivoksesta. Menomatkan poraukset määräävät paluureitit. Ensimmäinen Cave Bat pakottaa ajoittamaan liikkeen. | Hylätty kaivos, rikkinäiset puurakenteet ja ruostuneet kiskot. |
| **7. The Nest** | Useita eristettyjä rottapesäkkeitä. Valikoiva poraus pitää osan suljettuina. Yksi huono räjäytys voi yhdistää useita pesiä. | Hylätyt kaivoskäytävät, katkeilevat kiskot ja pesäkkeistä kantautuva rapina. |
| **8. Dead End** | Kallio erottaa lähekkäisiä alueita. Umpikujat ja vaihtoehtoiset porausreitit vaativat pakotien suunnittelua. Mutant Mole pääsee ruskean seinän läpi. | Tummat kiteet, sumu ja syvyyksistä kantautuvat äänet. |
| **9. Into the Abyss** | Moniosainen luolasto yhdistää aiemmat vaarat. Valitse risteyksissä turvallinen kiertotie tai vaarallinen oikotie. Helposti haettavia lisäresursseja on vähän. | Syvyyksien luolat, tummat kiteet, sumu ja uhkaavat kumahdukset. |
| **10. The Burrower** | Tutki luolasto ennen loppukohtaamista. Pomo muuttaa kulkureittejä taistelun aikana. Hae sen pudottama avain ja saavuta viimeinen ovi, jolloin Game Complete avautuu. | Massiiviset halkeamat ja maanalaiset järistykset ennakoivat loppuvastusta. |

## Reitit, näkyvyys ja resurssit

Suunnittele kenttä pelaajalle, joka läpäisee sen vain kerran. Merkitse ensin tärkeimmät pulmat ja vaarapaikat. Johda eri reitit niihin takaisin. Pelaaja saa ennakoida vaaran ja välttää jahdin hyvällä ratkaisulla.

- Käytä luonnostelussa suuntaa antavaa jakoa **70 % yhteistä etenemistä, 20 % paikallisia vaihtoehtoja ja 10 % vapaaehtoista tutkimista**. Jakoa ei lasketa ruuduista. Se kuvaa sitä, kuinka suuri osa kokemuksesta on yhteinen.
- Anna ennen haarautumista vihje valinnan seurauksista. Esimerkiksi rapina paljastaa vaaran ja valokeilassa näkyvä saviseinä kertoo hitaammasta pakotiestä.
- Käytä kenttää 3 vertailukohtana poraamisen määrälle. Suosi avointa tilaa siirtymillä. Perustele saviseinä suojalla, valmistautumisella, riskillä tai palkinnolla.
- Rytmitä tutkiminen, ennakkovaroitus, kohtaaminen, pako ja hengähdystauko. Kentässä 4 tavoitellaan kahta erillistä takaa-ajotilannetta, joiden välissä on aikaa suunnitella. Ainakin yhdessä pelaaja voi porata pakotien jahdin aikana.
- Tarkista lyhin reitti sekä pelaajan mahdollisuus edetä aina ensimmäiseen näkyvään käytävään. Jos tärkein pulma jää molemmissa huomaamatta, muuta haarojen liittymäkohtaa. Sivupalkinnon saa ohittaa.

- **Kallio** määrää pysyvät kiertotiet ja suojaa räjähdyksiltä. **Ruskea maa** sulkee näköyhteyden ja eristää rotat. Kesken jätetty poraus säilyy, joten pelaaja voi valmistella pakotien puhkaisematta seinää. **Avoin käytävä** suosii nopeaa pakoa, mutta myös takaa-ajoa.
- Vaihtele pitkiä turvallisia reittejä, nopeita vaarallisia käytäviä ja itse porattavia oikoteitä. Hyödynnä pystykuiluja, silmukoita ja toisiinsa liittyviä luolia. Tarkista erikseen, miten poraus ja räjäytykset muuttavat paluumatkaa.
- Vaihtele avaimen ja oven löytymisjärjestystä. Jos ovi näkyy ensin, tee sen ympäristöstä muistettava. Jos avain löytyy ensin, uloskäynnin etsiminen kantaa loppumatkan. Vältä tarpeetonta edestakaista kulkemista.
- Sijoita sydämet ja lisädynamiitit niin, että sivureitin hyötyä voi verrata vaaraan. Tavalliset kentät on voitava läpäistä ilman dynamiittia. Kentissä 5 ja 10 sitä tarvitaan pomon tappamiseen.
- Säilytä moderni cartoon-tyyli ja harmaan kallion sekä ruskean maan erottuvuus myös sumussa. Arvioi reitit otsalampun rajatussa valossa. Seinät kätkevät kohteet, mutta suuntaäänet, rapina ja lähestyvän vaaran syke auttavat ennakoimaan kohtaamisia.

## Vihollisten käyttäytyminen

| Ensikohtaaminen | Käyttäytyminen ja vaikutus kenttään |
| --- | --- |
| 2 · Cave Rat | Ruskea rotta partioi avoimessa käytävässä ja jahtaa suoraan. Anna pelaajalle ensimmäisellä kerralla vapaa perääntymissuunta. |
| 3 · Flanker Rat | Harmaanvioletti rotta voi reagoida parinsa takaa-ajoon ja pyrkii sivustalle. Risteys tai silmukka mahdollistaa kiertämisen. |
| 5 · Rat King | Suuri rotta liikkuu tavallista rottaa hitaammin. Äänimerkki ennakoi nopeaa hyökkäystä. Kallion ympärillä on tilaa väistää. |
| 6 · Cave Bat | Lepakko hyökkää nopein lentopyrähdyksin. Ensikohtaamisessa pelaaja ehtii havaita hyökkäysrytmin ja väistää. |
| 8 · Mutant Mole | Myyrä porautuu ruskean maan läpi. Pysyvä kallio ohjaa sen lähestymissuuntaa. |
| 10 · The Burrower | Jättiläismyyrä rikkoo ruskeaa maata ja muuttaa reittejä. Ääni ja maan järinä ennakoivat hyökkäystä. Käytös muuttuu pomon vahingoittuessa. Kallio säilyy. |

## Pomotaistelut

1. **Valmistautuminen.** Tavallisessa luolastossa voi etsiä sydämiä ja dynamiittia ennen pomon aluetta.
2. **Kohtaaminen.** Alueelle saapuminen käynnistää taistelun. Uhkaava ääni ja lyhyt kameran tärähdys ilmoittavat alusta. Noudata Camera Shake -asetusta. Näytön yläreunaan tulevat pomon nimi ja elämäpalkki. Poran palautumismittari näkyy vain taistelun ajan.
3. **Torjunta.** Kun pora on valmis, pelaaja suuntaa sen edestä lähestyvää pomoa kohti. Onnistunut torjunta tainnuttaa pomon hetkeksi ja antaa aikaa paeta tai jättää dynamiitin. Pora ei tee vahinkoa eikä vaikuta tavallisiin rottiin. Maa-aineksen poraus toimii myös palautumisen ajan.
4. **Palautuminen.** Valmiin poran kärki hehkuu. Onnistuneesta torjunnasta kuuluu ääni ja pomon animaatio osoittaa tainnutuksen. Mittari tyhjenee punaiseksi, täyttyy keltaisena ja välähtää vihreänä valmistuessaan. Sama ajastin määrää poran palautumisen ja pomon vastustusajan. Pomo jatkaa jahtia ennen seuraavaa mahdollista torjuntaa.
5. **Dynamiitin loppuminen.** Jos varasto on tyhjä taistelun alussa tai tyhjenee sen aikana, alueelle ilmestyy viiveellä yksi kerättävä dynamiitti. Pelaajan on selvittävä odotuksesta ja päästävä hakemaan panos. Jos heitto menee ohi ja varasto tyhjenee uudelleen, sama viive alkaa alusta.
6. **Voitto.** Molemmat pomot on tapettava dynamiitilla. Kentän ainoa avain tulee kerättäväksi vasta pomon kuollessa. Joe kerää avaimen ja poistuu ovesta.

### Pelitestien lähtöarvot

| Säädettävä arvo | Rat King | The Burrower |
| --- | ---: | ---: |
| Tappamiseen tarvittavat räjähdysosumat | 3 | 5 |
| Tainnutuksen kesto | 1,5 s | 1 s |
| Palautuminen tainnutuksen alusta | 6 s | 8 s |
| Lisädynamiitin viive varaston tyhjennyttyä | 10 s | 15 s |

Ron arvioi pelatessa erityisesti lisädynamiitin odotusajan ja tainnutuksen toimivuuden. Ratkaise ennen kyseisen kentän toteutusta torjunnan tarkka osumahetki, lisäpanoksen sijoittelu ja loppuvastuksen käyttäytymisen muutokset.

## Kenttäkohtainen työjärjestys

1. **Piirrä kartta.** Merkitse aloitus, maastot, avain tai pomon alue, ovi, kerättävät, viholliset ja niiden kulkureitit. Näytä vaihtoehtoiset ratkaisut sekä meno- ja paluumatkan vaarat. Suunnittele kartat loogisuuden perusteella, että pelaajalle tulee sopivasti puzzlea läpäistä kenttä. Ron hyväksyy kartan ennen toteutusta.
2. **Toteuta yksi kenttä** maastoineen, kohtaamisineen, äänineen ja visuaalisine yksityiskohtineen. Käytä käsin suunniteltua kenttädataa. Käytä pelisuunnittelussa logiikkaa pelaajan näkökulmasta joka ottaa kaikki pelin yksityiskohdat huomioon.
3. **Testaa teknisesti.** Tarkista maaston rajat, kohteiden saavutettavuus, näkyvyys, törmäykset ja vihollisten reitit myös maaston muuttuessa. Testaa tauko, uudelleenaloitus, oven toiminta ja tallennus. Varmista, että edellisen version tallenne avaa uuden kentän aiempien kenttien läpäisyn jälkeen.
4. **Testaa pomokentissä** tyhjä varasto jo taistelun alussa, toistuvat ohiheitot, uuden panoksen saavutettavuus, tainnutuksen vastustusaika ja avaimen saaminen vain voitosta.
5. **Pelaa ja hio.** Ron arvioi opittavuuden ilman ohjeita, reittien mielekkyyden, väistöajan, tunnelman ja läpäisyajan. Tarkista myös yhden elämän aloitus ja kolmen elämän uudelleenyritys. Viimeistele kenttä palautteen perusteella ennen seuraavaa.

Arvioi vaikeustason kehitys kenttien 3, 5, 8 ja 10 jälkeen. Vaiheessa 4.4 pelaa koko peli läpi tietokoneella. Vaiheessa 5 varmista puhelimella ohjattavuus, mittarien luettavuus ja suorituskyky.
