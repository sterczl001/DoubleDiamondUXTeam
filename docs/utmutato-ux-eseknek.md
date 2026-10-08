# TARS-UX: útmutató UX-eseknek

**Állapot: Draft — szakmai és kezdő felhasználói ellenőrzésre vár.**

**Verzió:** r4 · **Dátum:** 2026-10-08 · **Szerző:** TARS-UX System Optimizer

Előző változat: r3 (a módosítás előtti példány a Copilot session workspace-ben
megőrizve). Változás: pontosítottuk a TARS-kapcsolatot, a már létező termékhez
való első belépést, valamint az öt TARS-UX támogató agent megkülönböztető
megjelenített nevét; forrás: felhasználói kérés és az approved
agent-name-disambiguation brief.

**Vonatkozó rendszer:** 5.0.0 · **Fő környezet:** VS Code + GitHub Copilot

Ha a TARS-t is használod, külön mappában és külön chatben indítsd.
Ez a rendszer **`TARS-UX`** parancsot vár, nem `TARS`-t. Az agentválasztóban
a stabil belső azonosítók és fájlnevek helyett az egyértelmű TARS-UX megjelenített
neveket keresd: TARS-UX Workflow Coordinator, TARS-UX Prompt Specialist,
TARS-UX Learning Coach, TARS-UX Knowledge Maintainer és TARS-UX System Optimizer.
Részletes
[együttélési és frissítési útmutató](coexistence.md).

## Röviden: támogatás, nem helyettesítés

A TARS-UX AI-segítőket szervez egy átlátható UX-folyamat köré. Segít rendszerezni
az információkat, kérdéseket feltenni, alternatívákat előkészíteni, hiányokat
észrevenni és követhetően dokumentálni a munkát.

**Nem váltja ki a UX-est.** Nem helyettesíti a felhasználókkal való kapcsolatot,
a kutatási munkát, a szakmai ítélőképességet vagy a felelős döntéshozatalt.
Az AI javaslatot készít; a csapat vizsgálja meg, hogy az a valós helyzetben jó-e.

A cél nem az, hogy minél gyorsabban legyen sok képernyő. A cél egy következetesebb
designfolyamat és jobban alátámasztott eredmény. Ez támogatási lehetőség, nem
garancia: a jobb minőséget valódi munkával és megfelelő validálással kell igazolni.

> A TARS-UX a TARS UX-feladatokra specializált alprojektje; ugyanaz a TARS
> fejlesztői csapat áll mögötte.
> Nem jóváhagyott vagy kínált Siemens FT D EU Agentic AI megoldás.
> Használat előtt ellenőrizd a szervezeted AI-, adatkezelési és hozzáférési szabályait.

## Mikor lehet hasznos?

| Helyzet | Miben segíthet? | Mi marad a te feladatod? |
|---|---|---|
| Sok a szétszórt információ | Összefoglalás, források és nyitott kérdések rendezése | A források és értelmezések ellenőrzése |
| Túl hamar kezdünk képernyőt rajzolni | A probléma, érték és követelmények tisztázása | Annak eldöntése, hogy jó problémán dolgozunk-e |
| Kimaradnak állapotok | Hibák, visszajelzések, megszakítás és helyreállítás áttekintése | A valós környezet és következmények megítélése |
| Következetlen a UI vagy a szöveg | Design-system- és UX-writing-szempontok ellenőrzése | A kontextushoz illő megoldás kiválasztása |
| Nehéz átadni vagy folytatni a munkát | Döntések, források és változások összekapcsolása | Felelősök, jóváhagyások és nyitott ügyek rendezése |

Nem kell minden feladathoz a teljes folyamatot futtatni. Egy szűk kutatási vagy
szövegezési kérdés önállóan is kezelhető; a kötelező jóváhagyásokat nem lehet
egyszerűen elhagyni. A folyamat arányosítását kérheted, a fáziskihagyás szabályozott.

## Öt fogalom, amit elég ismerned

- **Agent:** egy szerepre felkészített AI-segítő. Nem emberi szakértő, és tévedhet.
- **Skill:** egy újrahasználható munkamódszer, amelyet a segítő követ.
- **Workspace:** a VS Code-ban megnyitott munkamappa.
- **Draft:** ellenőrzésre váró változat, nem jóváhagyott eredmény.
- **MCP:** kapcsolat az AI és például a Figma vagy egy design-system tudásbázisa között.
  A kapcsolat megléte nem jelent automatikus hozzáférést vagy írási engedélyt.

## Milyen segítők dolgoznak együtt?

| Lépés | Segítő | Mire számíts? |
|---|---|---|
| 0. Miért és kinek? | Product Owner | Probléma, érték, hatókör és termékszintű sikerkritériumok |
| 1. Mit tudunk? | UX Desk Researcher; szükség esetén UX Data Analyst | Másodlagos források, illetve engedélyezett analitika és azok korlátai |
| 2. Minek kell teljesülnie? | UX Requirements Engineer | Ellenőrizhető UX-követelmények és elfogadási kritériumok |
| 3. Hogyan szerveződjön? | UX Architect | Információs architektúra, navigáció, magas szintű felhasználói folyamatok |
| 4. Hogyan működjön? | Interaction Designer | Állapotok, műveletek, visszajelzés, kontroll és helyreállítás |
| 5. Hogyan jelenjen meg? | Figma-GUI Designer; UX Writer | Szerkeszthető design és kontextushoz illő szöveg, ha a szükséges eszközök elérhetők |
| 6. Mi működik, mi kérdéses? | Usability QA | Ellenőrzések, végrehajtott tesztek és a megmaradó hiányok |
| 7. Hogyan adjuk át? | Documentation Writer | Követhető dokumentáció; kérésre, megfelelő hozzáféréssel FigJam-kísérő |

A UX Writer már az interakciótervezés közben együttműködhet; a végleges szövegnek
az elfogadott működéshez kell igazodnia. A Figma-tervezés az adott hatókör
interakcióinak jóváhagyását követi. A többi segítő a koordinációt, tanulást és
a rendszer karbantartását szolgálja. Nem kell mind a 15 agentet kézzel indítanod.

**Fontos különbségek:** a desk research nem felhasználói interjú; az analitika
nem bizonyítja a motivációt; a kattintásos AI-teszt nem felhasználói usability teszt.
A forrásmegfelelés, szakértői review és felhasználói validálás külön bizonyíték.

## Beüzemelés: VS Code + GitHub Copilot

Nem kell programoznod. Az első alkalommal viszont szükséged lehet IT- vagy
technikai segítségre, főleg vállalati hozzáférés, PowerShell és MCP esetén.

### 1. Hozzáférések és programok

Kérj vagy ellenőrizz:

- szervezeted által engedélyezett **GitHub Copilot-hozzáférést** és hozzá illő fiókot;
- hozzáférést a [TARS-UX repositoryhoz](https://code.siemens.com/evosoft_proudct_designer_team/tars-ux);
- jóváhagyott [Visual Studio Code](https://code.visualstudio.com/download) és
  [Git](https://git-scm.com/downloads) telepítést;
- jóváhagyott **Node.js 20+** környezetet: az aktiválási hookok és a Core-cél
  ellenőrzése ezt használják; telepítéséhez kérhetsz technikai segítséget;
- **PowerShell 7 (`pwsh`)** elérhetőséget a TARS-UX konfigurációs és ellenőrző
  eszközeihez. Windows alatt a régi Windows PowerShell nem ugyanaz;
- a később használt Figma-, design-system- és tesztkörnyezet-jogosultságokat.

A Copilot-fiók és a Siemens Git-hozzáférés két külön hozzáférés.
Ne használj személyes AI-előfizetést vállalati adatokhoz külön engedély nélkül.
A modellhasználatnak költsége és kerete lehet; egyeztess a felelősöddel.

### 2. A munkamappa letöltése

1. Nyisd meg a repository weboldalát, és a **Clone** lehetőségnél másold ki
   az IT által javasolt címet. Kezdőként kérj segítséget a HTTPS/SSH választáshoz.
2. VS Code-ban nyisd meg a **View → Command Palette** menüt.
   Gyorsbillentyű: Windows `Ctrl+Shift+P`, macOS `Cmd+Shift+P`.
3. Keresd meg a **Git: Clone** parancsot, illeszd be a címet, válassz helyi mappát.
4. Az azonosítási ablakban jelentkezz be; utána nyisd meg a letöltött mappát.
5. Csak ismert, engedélyezett forrás esetén fogadd el a mappa megbízhatóságát.

**Akkor jó:** bal oldalt látod a README-t és a rendszer mappáit, köztük a
`.github` és `.core` mappát. Ne csak egyetlen dokumentumot nyiss meg.
Ne válaszd a **Publish to GitHub** lehetőséget: ez nem a belső projekt publikálása.

### 3. Copilot bekapcsolása

1. A VS Code Copilot-menüjében válaszd a **Use AI Features** vagy bejelentkezési
   lehetőséget; kövesd a fiókodnak megfelelő lépéseket.
2. Nyisd meg a **Chat** nézetet. Ha nem találod, használd a **View** menüt.
3. Válassz a csapatod által engedélyezett, a fiókodban ténylegesen elérhető modellt.
4. Ellenőrizd a chat agentválasztójában vagy a **Chat: Open Customizations**
   felületen, hogy megjelennek-e a repository agentjei, például `tars-ux-product-owner`.

A felület elnevezései verziótól függhetnek. Ne hozz létre új agenteket a
beüzemeléshez: a definíciók már a repository részei. Ne futtass `/init`-et pusztán
a TARS-UX indításához; az meglévő instrukciók mellett felesleges új fájlokat készíthet.

### 4. TARS-UX indítása és a konfiguráció ellenőrzése

A munkamappa chatjébe írd:

```text
TARS-UX
```

**Akkor jó:** TARS-UX Welcome jelenik meg verzióval, domain-, docs-, approval- és
execution-beállításokkal. Az agentválaszok `TARS-UX | …` előtaggal érkeznek.
Ez még nem bizonyítja, hogy minden külső eszköz és agentindítás működik.

Kezdéshez maradj a megjelenített alapértékeknél, a párhuzamos végrehajtásnál a
`0` módnál. Ha beállítás hiányzik, kérj vezetett segítséget a chatben:

```text
TARS-UX config setup quick
```

Ha a rendszer `pwsh`-hiányt vagy ellenőrzési hibát jelez, állj meg és kérj
technikai segítséget. Ne tekintsd sikeres beüzemelésnek az átugrott ellenőrzést.
Elsőként ne domain-, licensing- vagy automatikus jóváhagyási szabályokat módosíts.

## Ha már létezik a termék: így kezdd

Nem kell a termék repositoryjába bemásolnod a TARS-UX Core-t. Maradjon a Core
saját mappájában és chat-munkamenetében; a meglévő termék külön célprojekt.
Ha a TARS-t is használjátok, annak Core-ja és munkamenete is külön maradjon.

1. **Kezdd olvasási hozzáféréssel.** A TARS-UX chatben add meg a termék
   repository teljes helyi útvonalát:

   ```text
   TARS-UX repository register <termék-repository-útvonala> --read-only
   ```

   Így a célprojekt kezdetben nem írható. Ha később változtatást kérsz,
   előbb tisztázzátok, milyen fájl vagy Figma-terület írható. Az első áttekintést
   kérd csak a chatbe; ne mentsen jelentést a termék repositoryjába.
2. **Ellenőrizd a kiválasztott projektet.** Kérd le a `TARS-UX repository status`
   eredményét, majd válaszd ki a projektazonosítót:

   ```text
   TARS-UX repository select <projekt-azonosító>
   ```

   A kiválasztás csak az aktuális munkamenetre érvényes. Ha nem egyértelmű,
   melyik repository a cél, ne folytasd találgatással.
3. **Nézzetek meg egy konkrét folyamatot vagy képernyőt.** Például:

   ```text
   TARS-UX reverse engineer a jelenlegi belépési és jelszó-visszaállítási folyamat
   ```

   Kérd, hogy először különítse el a megfigyelhető jelenlegi működést, a
   jóváhagyott UX-dokumentumokat, az elérhető kutatási bizonyítékokat, az
   ismeretleneket és a kérdéseket. A meglévő felület azt mutatja, mi történik
   ma; önmagában nem bizonyítja, hogy ez a kívánt vagy jóváhagyott megoldás.
4. **Csak ezután fogalmazd meg a fejlesztendő UX-feladatot.** Add meg a
   felhasználói problémát, az érintetteket, a kívánt eredményt, a rendelkezésre
   álló bizonyítékot és a korlátokat. Például:

   ```text
   TARS-UX A jelszó-visszaállítást szeretnénk érthetőbbé tenni az első alkalommal
   belépő felhasználóknak. A jelenlegi folyamatot és az engedélyezett
   visszajelzéseket vedd alapul. Először foglald össze a tényeket, a hiányokat és
   a kérdéseket; ne tervezz és ne írj fájlba, amíg nem egyeztettük a hatókört.
   ```

Ha nincs még `.tars-ux/project.json`, a TARS-UX nem hozhatja létre csendben.
Írásra jogosult projekt esetén a `TARS-UX repository init-tpi <útvonal>` külön,
jóváhagyandó inicializálás; kérj technikai segítséget, ha a cél vagy az
engedélyezés nem világos. Ne használd vagy módosítsd a másik Core `.tars/`
beállításait. Részletek: [TARS és TARS-UX együttélése](coexistence.md).

### 5. Biztonságos első próba

Új chatben indítsd a TARS-UX-t, majd az indulás után küldd el:

```text
TARS-UX Egy fiktív belső eseményjelentkezés UX-feladatát szeretném tisztázni.
A résztvevőnek tudnia kell, hogy a jelentkezése sikerült-e.
Most csak a problémát, célcsoportot és nyitott kérdéseket dolgozzuk fel.
Ne írj Figma-fájlba, ne használj valódi személyes adatot, és ne commitolj vagy pusholj.
Az ismeretlen állításokat jelöld; ne találj ki kutatási eredményt.
```

**Ezt ellenőrizd:** visszakérdez-e a hiányokra; elkülöníti-e a tényeket és
ismeretleneket; tiszteletben tartja-e a hatókört; meg tudod-e nyitni a mentett
Draftot, ha készült. Ha valamelyik nem teljesül, a próba nem sikeres.
Ne hagyj jóvá tartalmat csak azért, hogy a folyamat továbbhaladjon.

## Hogyan dolgozz vele a saját feladatodon?

Add meg: **milyen döntéshez kérsz segítséget, kik az érintettek, mit tudtok már,
milyen forrás használható, és mit nem tehet az agent.** Hivatkozz konkrét
dokumentumokra és engedélyezett Figma-célokra. Hiányzó információt mondj ki.

Például: „A hibából való visszatérést akarjuk javítani. Ez a jelenlegi működés,
ezek a kutatási megfigyelések. Először az ismeretleneket és kockázatokat listázd,
ne tervezz még új képernyőt.” Az eredményt beszéljétek át a csapattal.

### Jóváhagyás: tartalmi döntés, nem tovább gomb

- A `TARS-UX approval` megmutatja az aktív szabályokat. Az alap `default` módban
  az eredmény jóváhagyásához a jelzett fájlt neked kell módosítanod.
- Nyisd meg a chatben hivatkozott dokumentumot, olvasd át; csak ha valóban
  elfogadod, állítsd a `Status: Draft` értéket `Status: Approved`-ra.
  Mentsd (`Ctrl+S` / `Cmd+S`), majd erősítsd meg a chatben.
- Ha nem jó, add meg az okot, és kérj javítást. A rendszer kezelje az elutasítást
  az aktív szabály szerint; ne írj Approved-ot egy hibás eredményre.
- A következő fázis indítására adott igen külön esemény, nem helyettesíti
  az előző eredmény jóváhagyását.
- Más beállításban a jóváhagyás történhet chatben vagy automatikusan.
  **Az automatikus státusz nem emberi review és nem felhasználói validálás.**
  Kezdéshez ne válts automatikus módra a megállások elkerüléséért.

A dokumentumok szöveges, `.md` formátumúak. VS Code-ban a Markdown Preview
olvasóbarát nézetet ad. Alapból a brief a `docs/tars-ux/briefs/`, a UX-munka a `docs/tars-ux/ux/`,
az átadási dokumentáció a `docs/tars-ux/features/` alatt készül; más elhelyezés konfigurálható.

## Figma és további eszközök: csak amikor szükséges

Az alap problématisztázó próbához nincs szükség Figma- vagy Siemens MCP-kapcsolatra.
Az integrációk induláskor felajánlhatók: csak engedélyezett szolgáltatót indíts,
és kérj segítséget a nem használt kapcsolatok helyi kikapcsolásához.

- **Figma:** a repository a helyi Desktop MCP-t jelöli meg. A Figma Desktopban
  megnyitott fájlhoz engedélyezni kell a szervert; az aktuális csomag- és
  jogosultsági feltételeket ellenőriztesd. Távoli kapcsolódás külön opció.
- **VS Code MCP:** az **MCP: List Servers**, illetve **MCP: Add Server**
  felületen technikai segítővel ellenőrizd az észlelést és a kapcsolatot.
  Ne feltételezd, hogy egy konfigurációs fájl jelenléte működő szervert jelent.
- **Siemens iX / Element:** jóváhagyott Node.js 20+ környezet, megfelelő token
  és a projekt design-system-verziójához illesztett beállítás szükséges.
  Ezt ne találgatással vagy token chatbe másolásával oldd meg.
- **Olvasás és írás külön:** először egy engedélyezett fájl olvasását próbáljátok.
  Szerkesztéshez nevezd meg a célfájlt és módosítható területet, és őrizzetek
  visszaállítható előző változatot. A design-library nem automatikusan munkacél.
- **FigJam:** kérhető vizuális kísérő, egy gondolat/post-it elrendezéssel.
  Szükséges az elérhető íróeszköz és külön célengedély; Markdownból nem lesz
  magától board. A létrehozott tartalmat ténylegesen nyissátok meg és ellenőrizzétek.
- **Böngészős teszt:** engedélyezett tesztkörnyezet és tesztadat kell.
  Ne adj engedélyt éles adatok törlésére, vásárlásra vagy valódi üzenetküldésre.

Részletes technikai háttér: [MCP-beállítások](../.core/configs/mcp-setup.md).
Az elérhető írási funkciókat és költséget mindig az adott kliensben ellenőrizzétek;
egy Figma-olvasókapcsolat nem bizonyít szerkesztési képességet.

## Ha elakadsz

| Jelenség | Első biztonságos lépés |
|---|---|
| Nem tudod letölteni a repositoryt | Kérj Git-hozzáférést; vállalati hálózat/VPN és azonosítás ellenőrzése |
| Copilot nem érhető el | Ellenőriztesd a fiókot, előfizetést és szervezeti engedélyezést |
| Agentek nem jelennek meg | A teljes munkamappát nyisd meg; ellenőrizd a workspace trustot és a VS Code verzióját |
| Agentindítás modellhibát ad | **Developer: Reload Window**, elérhető modell ellenőrzése; ne írj `model: auto`-t az adapterbe |
| TARS-UX nem TARS-UX-ként válaszol | Ellenőrizd a munkamappát és instrukciók betöltését; új chatben próbáld újra, tartós hibát jelents |
| MCP 401/403 vagy bejelentkezést kér | Jogosultság és hitelesítés ellenőrzése; a tiltott forrást ne tekintsd átnézettnek |
| Nincs Figma-írás vagy böngésző | Kérj megfelelő integrációt, vagy fogadj el explicit szűkített review-t; ez nem végrehajtott teszt |
| Sok fájlt módosítana vagy rossz célra ír | Állítsd le, pontosítsd a célmappát és hatókört; ne hagyd jóvá a műveletet |

Hibajelzéskor add meg a rendszer- és kliensverziót, a lépést, a várt és tényleges
eredményt, valamint a kitakart hibaüzenetet. Ne küldj tokent vagy érzékeny képernyőképet.
A modellöröklés VS Code-os agentindítása ebben a projektben még nem tekinthető
általánosan igazoltnak; a reload javaslat, nem garantált megoldás.

## Adatok, mentés és együttműködés

Csak engedélyezett adatot adj át. Interjúk, analitika és képernyőképek előtt
ellenőrizd a szükséges anonimizálást, hozzáférést és megőrzési feltételeket.
A cég AI-szabályzata fontosabb annál, hogy technikailag feltölthető-e egy fájl.

A mentés helyi fájlt készít. A **commit** helyi verziót rögzít, a **push**
feltölti a megadott távoli repositoryba. Ezek nem UX-jóváhagyások.
Ne pusholj csapatfolyamat nélkül, és ne nyomj **Discard Changes**-t ismeretlen
változásokra. Frissítés előtt mentsétek és rendezzétek a saját munkát; ütközésnél
kérj segítséget. A TARS-UX központi működését ne írd át egy projektpreferencia miatt.

## Más környezetek röviden

- **GitHub Copilot CLI:** terminálalapú felület, technikai belépési segítséggel;
  a [CLI-útmutató](../.github/TARS-UX-CLI.md) szerint indul.
- **Claude Code:** külön hozzáférés és költség; a [Claude-belépő](../CLAUDE.md)
  és a hozzá tartozó parancsok érvényesek.
- **AWS Kiro:** a [Kiro-belépő](../.kiro/steering/tars-ux.md) irányít; CLI-ben
  a TARS-UX CLI-bootstrap szabályait is követni kell.

A szerepek központi forrása közös, de a modellek, eszközök és engedélyek eltérnek.
Egy platformon sikeres próba nem igazolja a másik működését.

## Mikor állsz készen valódi feladatra?

- [ ] Engedélyezett fiókkal és adatokkal dolgozol; a repository és chat megnyílik.
- [ ] A TARS-UX betölt, és egy tényleges agentfeladat is hiba nélkül végrehajtható.
- [ ] Meg tudod nyitni, ellenőrizni és a szabály szerint jóváhagyni a Draftot.
- [ ] A használni kívánt külső eszközök képességeit és célengedélyét kipróbáltátok.
- [ ] Tudod, mi maradt ellenőrizetlen, ki dönt róla, és kitől kérhetsz segítséget.

Ha szükséges elem nem teljesül, csak a bizonyítottan működő, engedélyezett
hatókörben kezdj dolgozni. Ez az útmutató nem kezdőkkel validált beüzemelési
eredmény: a csapat első próbájának tapasztalatai alapján pontosítani kell.

## Források és frissítés

VS Code/Copilot felülethez ellenőrzött hivatalos források, 2026-10-08:
[Copilot setup](https://code.visualstudio.com/docs/setup/copilot),
[Git clone](https://code.visualstudio.com/docs/sourcecontrol/repos-remotes),
[custom agents](https://code.visualstudio.com/docs/agent-customization/custom-agents),
[MCP-kezelés](https://code.visualstudio.com/docs/agent-customization/mcp-servers).
A Microsoft Learn kereső ebben a munkamenetben nem volt elérhető; a hivatkozott
VS Code dokumentációt közvetlenül olvastuk.

TARS-UX-szabályok: [README](../README.md), [aktiválás](../.core/instructions/tars-activation.md),
[workflow](../.core/instructions/workflow.md),
[jóváhagyás](../.core/instructions/approval-governance.md).
Frissítéskor őrizd meg az előző verziót; rögzítsd a változás okát és forrását.
