# Vocabulary Word Pictures — Model, Licence & Import (IMG-002)

Vocabulary illustrations under `app/assets/media/words/` are original flat vector-style illustrations of general road and driving vocabulary (never traffic signs).

## Generator & Licence

- **Model**: FLUX.2 klein 4B (running locally on the owner’s Mac)
- **Licence**: Apache-2.0 model, locally generated original artwork; each bundled image was individually reviewed and approved by the product owner.
- **Format & dimensions**: Resized to 512 px JPEG at quality 80 (`sips -s format jpeg -s formatOptions 80 -Z 512`).
- **Policy**: Traffic signs are never AI-generated; real road signs come exclusively from Wikimedia Commons (see `docs/content/SIGNS.md`).

## Re-running the importer

```bash
cd tools/content
dart run bin/import_pictures.dart
dart run bin/build_pack.dart
```

## Bundled vocabulary pictures (348 matched · 12.33 MB)

| Concept ID | Image ID | Lemma (IT) | Meaning (EN) | Asset |
|---|---|---|---|---|
| `voc_abbagliante` | `img_adj_abbagliante` | abbagliante | dazzling, high-beam | `app/assets/media/words/img_adj_abbagliante.jpg` |
| `voc_abitato` | `img_adj_abitato` | abitato | built-up / inhabited | `app/assets/media/words/img_adj_abitato.jpg` |
| `voc_acceso` | `img_adj_acceso` | acceso | switched on/illuminated | `app/assets/media/words/img_adj_acceso.jpg` |
| `voc_agricolo` | `img_adj_agricolo` | agricolo | agricultural | `app/assets/media/words/img_adj_agricolo.jpg` |
| `voc_allacciato` | `img_adj_allacciato` | allacciato | fastened, secured, attached | `app/assets/media/words/img_adj_allacciato.jpg` |
| `voc_alzato` | `img_adj_alzato` | alzato | raised, elevated | `app/assets/media/words/img_adj_alzato.jpg` |
| `voc_anabbagliante` | `img_adj_anabbagliante` | anabbagliante | dipped-beam headlights | `app/assets/media/words/img_adj_anabbagliante.jpg` |
| `voc_anteriore` | `img_adj_anteriore` | anteriore | front or forward | `app/assets/media/words/img_adj_anteriore.jpg` |
| `voc_appendice` | `img_adj_appendice` | appendice | auxiliary, utility trailer | `app/assets/media/words/img_adj_appendice.jpg` |
| `voc_attraversamento` | `img_adj_attraversamento` | attraversamento | crossing | `app/assets/media/words/img_adj_attraversamento.jpg` |
| `voc_bagnato` | `img_adj_bagnato` | bagnato | wet | `app/assets/media/words/img_adj_bagnato.jpg` |
| `voc_bianco` | `img_adj_bianco` | bianco | white | `app/assets/media/words/img_adj_bianco.jpg` |
| `voc_blu` | `img_adj_blu` | blu | blue | `app/assets/media/words/img_adj_blu.jpg` |
| `voc_carrabile` | `img_adj_carrabile` | carrabile | accessible to vehicles | `app/assets/media/words/img_adj_carrabile.jpg` |
| `voc_centrale` | `img_adj_centrale` | centrale | central or middle | `app/assets/media/words/img_adj_centrale.jpg` |
| `voc_ciclabile` | `img_adj_ciclabile` | ciclabile | for bicycles; cycle | `app/assets/media/words/img_adj_ciclabile.jpg` |
| `voc_continuo` | `img_adj_continuo` | continuo | continuous or unbroken | `app/assets/media/words/img_adj_continuo.jpg` |
| `voc_destro` | `img_adj_destro` | destro | right-hand | `app/assets/media/words/img_adj_destro.jpg` |
| `voc_discontinuo` | `img_adj_discontinuo` | discontinuo | broken or dashed | `app/assets/media/words/img_adj_discontinuo.jpg` |
| `voc_dissestato` | `img_adj_dissestato` | dissestato | uneven or damaged | `app/assets/media/words/img_adj_dissestato.jpg` |
| `voc_extraurbano` | `img_adj_extraurbano` | extraurbano | outside a built-up area / extra-urban | `app/assets/media/words/img_adj_extraurbano.jpg` |
| `voc_fangoso` | `img_adj_fangoso` | fangoso | muddy | `app/assets/media/words/img_adj_fangoso.jpg` |
| `voc_fermo` | `img_adj_fermo` | fermo | stationary / stopped | `app/assets/media/words/img_adj_fermo.jpg` |
| `voc_ferroviario` | `img_adj_ferroviario` | ferroviario | railway-related | `app/assets/media/words/img_adj_ferroviario.jpg` |
| `voc_ghiacciato` | `img_adj_ghiacciato` | ghiacciato | icy or frozen | `app/assets/media/words/img_adj_ghiacciato.jpg` |
| `voc_giallo` | `img_adj_giallo` | giallo | yellow / amber | `app/assets/media/words/img_adj_giallo.jpg` |
| `voc_integrale` | `img_adj_integrale` | integrale | full or complete | `app/assets/media/words/img_adj_integrale.jpg` |
| `voc_lampeggiante` | `img_adj_lampeggiante` | lampeggiante | flashing, blinking | `app/assets/media/words/img_adj_lampeggiante.jpg` |
| `voc_parcheggiato` | `img_adj_parcheggiato` | parcheggiato | parked | `app/assets/media/words/img_adj_parcheggiato.jpg` |
| `voc_pedonale` | `img_adj_pedonale` | pedonale | pedestrian / for pedestrians | `app/assets/media/words/img_adj_pedonale.jpg` |
| `voc_posteriore` | `img_adj_posteriore` | posteriore | rear or at the back | `app/assets/media/words/img_adj_posteriore.jpg` |
| `voc_retrovisore` | `img_adj_retrovisore` | retrovisore | rear-view mirror | `app/assets/media/words/img_adj_retrovisore.jpg` |
| `voc_rettilineo` | `img_adj_rettilineo` | rettilineo | straight | `app/assets/media/words/img_adj_rettilineo.jpg` |
| `voc_ribaltante` | `img_adj_ribaltante` | ribaltante | tipping or tilting | `app/assets/media/words/img_adj_ribaltante.jpg` |
| `voc_ripido` | `img_adj_ripido` | ripido | steep; sharply inclined | `app/assets/media/words/img_adj_ripido.jpg` |
| `voc_rosso` | `img_adj_rosso` | rosso | red | `app/assets/media/words/img_adj_rosso.jpg` |
| `voc_semaforico` | `img_adj_semaforico` | semaforico | relating to traffic lights | `app/assets/media/words/img_adj_semaforico.jpg` |
| `voc_sottopasso` | `img_adj_sottopasso` | sottopasso | underpass, road tunnel | `app/assets/media/words/img_adj_sottopasso.jpg` |
| `voc_sporco` | `img_adj_sporco` | sporco | dirty, soiled, unclean | `app/assets/media/words/img_adj_sporco.jpg` |
| `voc_stretto` | `img_adj_stretto` | stretto | narrow | `app/assets/media/words/img_adj_stretto.jpg` |
| `voc_telonato` | `img_adj_telonato` | telonato | covered with tarpaulin | `app/assets/media/words/img_adj_telonato.jpg` |
| `voc_tornante` | `img_adj_tornante` | tornante | hairpin bend | `app/assets/media/words/img_adj_tornante.jpg` |
| `voc_tranviario` | `img_adj_tranviario` | tranviario | relating to trams | `app/assets/media/words/img_adj_tranviario.jpg` |
| `voc_urbano` | `img_adj_urbano` | urbano | urban / inside a town | `app/assets/media/words/img_adj_urbano.jpg` |
| `voc_vagante` | `img_adj_vagante` | vagante | stray or wandering | `app/assets/media/words/img_adj_vagante.jpg` |
| `voc_verde` | `img_adj_verde` | verde | green | `app/assets/media/words/img_adj_verde.jpg` |
| `voc_dietro` | `img_adv_dietro` | dietro | behind | `app/assets/media/words/img_adv_dietro.jpg` |
| `voc_acqua` | `img_noun_acqua` | acqua | water | `app/assets/media/words/img_noun_acqua.jpg` |
| `voc_aeroplano` | `img_noun_aeroplano` | aeroplano | airplane | `app/assets/media/words/img_noun_aeroplano.jpg` |
| `voc_agente` | `img_noun_agente` | agente | traffic or police officer | `app/assets/media/words/img_noun_agente.jpg` |
| `voc_ambulanza` | `img_noun_ambulanza` | ambulanza | ambulance (emergency vehicle) | `app/assets/media/words/img_noun_ambulanza.jpg` |
| `voc_animale` | `img_noun_animale` | animale | animal | `app/assets/media/words/img_noun_animale.jpg` |
| `voc_aquaplaning` | `img_noun_aquaplaning` | aquaplaning | loss of road contact | `app/assets/media/words/img_noun_aquaplaning.jpg` |
| `voc_asfalto` | `img_noun_asfalto` | asfalto | asphalt road surface | `app/assets/media/words/img_noun_asfalto.jpg` |
| `voc_asino` | `img_noun_asino` | asino | donkey | `app/assets/media/words/img_noun_asino.jpg` |
| `voc_asse` | `img_noun_asse` | asse | vehicle axle | `app/assets/media/words/img_noun_asse.jpg` |
| `voc_auto` | `img_noun_auto` | auto | car | `app/assets/media/words/img_noun_auto.jpg` |
| `voc_autoarticolato` | `img_noun_autoarticolato` | autoarticolato | articulated lorry/truck | `app/assets/media/words/img_noun_autoarticolato.jpg` |
| `voc_autobus` | `img_noun_autobus` | autobus | bus | `app/assets/media/words/img_noun_autobus.jpg` |
| `voc_autocaravan` | `img_noun_autocaravan` | autocaravan | motorhome / Campervan | `app/assets/media/words/img_noun_autocaravan.jpg` |
| `voc_autocarro` | `img_noun_autocarro` | autocarro | truck | `app/assets/media/words/img_noun_autocarro.jpg` |
| `voc_autocisterna` | `img_noun_autocisterna` | autocisterna | tanker vehicle | `app/assets/media/words/img_noun_autocisterna.jpg` |
| `voc_automobilista` | `img_noun_automobilista` | automobilista | car driver / motorist | `app/assets/media/words/img_noun_automobilista.jpg` |
| `voc_autosnodato` | `img_noun_autosnodato` | autosnodato | articulated bus | `app/assets/media/words/img_noun_autosnodato.jpg` |
| `voc_autospazzatrice` | `img_noun_autospazzatrice` | autospazzatrice | road-sweeping vehicle | `app/assets/media/words/img_noun_autospazzatrice.jpg` |
| `voc_autostrada` | `img_noun_autostrada` | autostrada | motorway | `app/assets/media/words/img_noun_autostrada.jpg` |
| `voc_autotreno` | `img_noun_autotreno` | autotreno | truck with trailer | `app/assets/media/words/img_noun_autotreno.jpg` |
| `voc_autoveicolo` | `img_noun_autoveicolo` | autoveicolo | motor vehicle (4+ wheels) | `app/assets/media/words/img_noun_autoveicolo.jpg` |
| `voc_autovettura` | `img_noun_autovettura` | autovettura | passenger car | `app/assets/media/words/img_noun_autovettura.jpg` |
| `voc_bagaglio` | `img_noun_bagaglio` | bagaglio | luggage | `app/assets/media/words/img_noun_bagaglio.jpg` |
| `voc_bambino` | `img_noun_bambino` | bambino | child | `app/assets/media/words/img_noun_bambino.jpg` |
| `voc_banchina` | `img_noun_banchina` | banchina | road shoulder | `app/assets/media/words/img_noun_banchina.jpg` |
| `voc_barra` | `img_noun_barra` | barra | bar or barrier arm | `app/assets/media/words/img_noun_barra.jpg` |
| `voc_barriera` | `img_noun_barriera` | barriera | barrier, gate, obstacle | `app/assets/media/words/img_noun_barriera.jpg` |
| `voc_bastone` | `img_noun_bastone` | bastone | cane or walking stick | `app/assets/media/words/img_noun_bastone.jpg` |
| `voc_batteria` | `img_noun_batteria` | batteria | vehicle battery | `app/assets/media/words/img_noun_batteria.jpg` |
| `voc_battistrada` | `img_noun_battistrada` | battistrada | tyre tread | `app/assets/media/words/img_noun_battistrada.jpg` |
| `voc_bicicletta` | `img_noun_bicicletta` | bicicletta | bicycle | `app/assets/media/words/img_noun_bicicletta.jpg` |
| `voc_biforcazione` | `img_noun_biforcazione` | biforcazione | road fork or split | `app/assets/media/words/img_noun_biforcazione.jpg` |
| `voc_binario` | `img_noun_binario` | binario | railway or tram track | `app/assets/media/words/img_noun_binario.jpg` |
| `voc_bivio` | `img_noun_bivio` | bivio | fork or junction | `app/assets/media/words/img_noun_bivio.jpg` |
| `voc_braccio` | `img_noun_braccio` | braccio | arm of a junction | `app/assets/media/words/img_noun_braccio.jpg` |
| `voc_brecciolino` | `img_noun_brecciolino` | brecciolino | fine gravel | `app/assets/media/words/img_noun_brecciolino.jpg` |
| `voc_buca` | `img_noun_buca` | buca | pothole or hole | `app/assets/media/words/img_noun_buca.jpg` |
| `voc_caduta` | `img_noun_caduta` | caduta | fall or falling | `app/assets/media/words/img_noun_caduta.jpg` |
| `voc_calotta` | `img_noun_calotta` | calotta | shell or outer casing | `app/assets/media/words/img_noun_calotta.jpg` |
| `voc_cambio` | `img_noun_cambio` | cambio | gearbox or change | `app/assets/media/words/img_noun_cambio.jpg` |
| `voc_camper` | `img_noun_camper` | camper | camper van/motorhome | `app/assets/media/words/img_noun_camper.jpg` |
| `voc_cancello` | `img_noun_cancello` | cancello | gate | `app/assets/media/words/img_noun_cancello.jpg` |
| `voc_cane` | `img_noun_cane` | cane | dog | `app/assets/media/words/img_noun_cane.jpg` |
| `voc_cantiere` | `img_noun_cantiere` | cantiere | roadworks site | `app/assets/media/words/img_noun_cantiere.jpg` |
| `voc_caravan` | `img_noun_caravan` | caravan | caravan or travel trailer | `app/assets/media/words/img_noun_caravan.jpg` |
| `voc_carburante` | `img_noun_carburante` | carburante | fuel | `app/assets/media/words/img_noun_carburante.jpg` |
| `voc_carico` | `img_noun_carico` | carico | load / cargo | `app/assets/media/words/img_noun_carico.jpg` |
| `voc_carreggiata` | `img_noun_carreggiata` | carreggiata | carriageway | `app/assets/media/words/img_noun_carreggiata.jpg` |
| `voc_carrello` | `img_noun_carrello` | carrello | trailer or trolley | `app/assets/media/words/img_noun_carrello.jpg` |
| `voc_carrozzeria` | `img_noun_carrozzeria` | carrozzeria | vehicle bodywork | `app/assets/media/words/img_noun_carrozzeria.jpg` |
| `voc_carrozzetta` | `img_noun_carrozzetta` | carrozzetta | sidecar for a motorcycle | `app/assets/media/words/img_noun_carrozzetta.jpg` |
| `voc_carrozzina` | `img_noun_carrozzina` | carrozzina | wheelchair or pushchair | `app/assets/media/words/img_noun_carrozzina.jpg` |
| `voc_casco` | `img_noun_casco` | casco | protective helmet | `app/assets/media/words/img_noun_casco.jpg` |
| `voc_casello` | `img_noun_casello` | casello | motorway toll booth | `app/assets/media/words/img_noun_casello.jpg` |
| `voc_cassone` | `img_noun_cassone` | cassone | cargo bed/container | `app/assets/media/words/img_noun_cassone.jpg` |
| `voc_cassonetto` | `img_noun_cassonetto` | cassonetto | large rubbish container | `app/assets/media/words/img_noun_cassonetto.jpg` |
| `voc_catadiottro` | `img_noun_catadiottro` | catadiottro | reflector | `app/assets/media/words/img_noun_catadiottro.jpg` |
| `voc_catena` | `img_noun_catena` | catena | snow chain | `app/assets/media/words/img_noun_catena.jpg` |
| `voc_cavalcavia` | `img_noun_cavalcavia` | cavalcavia | overpass or flyover | `app/assets/media/words/img_noun_cavalcavia.jpg` |
| `voc_cavalletto` | `img_noun_cavalletto` | cavalletto | motorcycle stand | `app/assets/media/words/img_noun_cavalletto.jpg` |
| `voc_cavo` | `img_noun_cavo` | cavo | cable | `app/assets/media/words/img_noun_cavo.jpg` |
| `voc_cellulare` | `img_noun_cellulare` | cellulare | mobile phone | `app/assets/media/words/img_noun_cellulare.jpg` |
| `voc_centro` | `img_noun_centro` | centro | centre / town centre | `app/assets/media/words/img_noun_centro.jpg` |
| `voc_cerchione` | `img_noun_cerchione` | cerchione | wheel rim | `app/assets/media/words/img_noun_cerchione.jpg` |
| `voc_ciclista` | `img_noun_ciclista` | ciclista | cyclist | `app/assets/media/words/img_noun_ciclista.jpg` |
| `voc_ciclomotore` | `img_noun_ciclomotore` | ciclomotore | moped | `app/assets/media/words/img_noun_ciclomotore.jpg` |
| `voc_ciclomotorista` | `img_noun_ciclomotorista` | ciclomotorista | moped rider | `app/assets/media/words/img_noun_ciclomotorista.jpg` |
| `voc_cintura` | `img_noun_cintura` | cintura | seat belt | `app/assets/media/words/img_noun_cintura.jpg` |
| `voc_cisterna` | `img_noun_cisterna` | cisterna | tank or tanker | `app/assets/media/words/img_noun_cisterna.jpg` |
| `voc_citta` | `img_noun_citta` | città | city or town | `app/assets/media/words/img_noun_citta.jpg` |
| `voc_coda` | `img_noun_coda` | coda | queue or tail end | `app/assets/media/words/img_noun_coda.jpg` |
| `voc_collisione` | `img_noun_collisione` | collisione | A vehicle impact | `app/assets/media/words/img_noun_collisione.jpg` |
| `voc_colonna` | `img_noun_colonna` | colonna | queue or column | `app/assets/media/words/img_noun_colonna.jpg` |
| `voc_colonnina` | `img_noun_colonnina` | colonnina | charging post/small post | `app/assets/media/words/img_noun_colonnina.jpg` |
| `voc_complesso` | `img_noun_complesso` | complesso | vehicle combination/assembly | `app/assets/media/words/img_noun_complesso.jpg` |
| `voc_conducente` | `img_noun_conducente` | conducente | driver | `app/assets/media/words/img_noun_conducente.jpg` |
| `voc_cono` | `img_noun_cono` | cono | roadwork cone | `app/assets/media/words/img_noun_cono.jpg` |
| `voc_coperta` | `img_noun_coperta` | coperta | blanket | `app/assets/media/words/img_noun_coperta.jpg` |
| `voc_cordolo` | `img_noun_cordolo` | cordolo | kerb or edging | `app/assets/media/words/img_noun_cordolo.jpg` |
| `voc_corsia` | `img_noun_corsia` | corsia | traffic lane | `app/assets/media/words/img_noun_corsia.jpg` |
| `voc_crocevia` | `img_noun_crocevia` | crocevia | crossroads | `app/assets/media/words/img_noun_crocevia.jpg` |
| `voc_cruscotto` | `img_noun_cruscotto` | cruscotto | dashboard | `app/assets/media/words/img_noun_cruscotto.jpg` |
| `voc_curva` | `img_noun_curva` | curva | bend | `app/assets/media/words/img_noun_curva.jpg` |
| `voc_danno` | `img_noun_danno` | danno | damage or harm | `app/assets/media/words/img_noun_danno.jpg` |
| `voc_delineatore` | `img_noun_delineatore` | delineatore | road delineator / guide post | `app/assets/media/words/img_noun_delineatore.jpg` |
| `voc_destra` | `img_noun_destra` | destra | right side / right | `app/assets/media/words/img_noun_destra.jpg` |
| `voc_discesa` | `img_noun_discesa` | discesa | downhill slope | `app/assets/media/words/img_noun_discesa.jpg` |
| `voc_distanza` | `img_noun_distanza` | distanza | distance | `app/assets/media/words/img_noun_distanza.jpg` |
| `voc_distributore` | `img_noun_distributore` | distributore | fuel pump/filling station | `app/assets/media/words/img_noun_distributore.jpg` |
| `voc_dosso` | `img_noun_dosso` | dosso | hill crest | `app/assets/media/words/img_noun_dosso.jpg` |
| `voc_escavatore` | `img_noun_escavatore` | escavatore | excavator, digger, machine | `app/assets/media/words/img_noun_escavatore.jpg` |
| `voc_estintore` | `img_noun_estintore` | estintore | fire extinguisher | `app/assets/media/words/img_noun_estintore.jpg` |
| `voc_fango` | `img_noun_fango` | fango | mud | `app/assets/media/words/img_noun_fango.jpg` |
| `voc_fascio` | `img_noun_fascio` | fascio | beam of light | `app/assets/media/words/img_noun_fascio.jpg` |
| `voc_fendinebbia` | `img_noun_fendinebbia` | fendinebbia | fog lights | `app/assets/media/words/img_noun_fendinebbia.jpg` |
| `voc_ferito` | `img_noun_ferito` | ferito | injured person | `app/assets/media/words/img_noun_ferito.jpg` |
| `voc_fiamma` | `img_noun_fiamma` | fiamma | flame; fire; burning | `app/assets/media/words/img_noun_fiamma.jpg` |
| `voc_fila` | `img_noun_fila` | fila | queue or line | `app/assets/media/words/img_noun_fila.jpg` |
| `voc_filobus` | `img_noun_filobus` | filobus | trolleybus | `app/assets/media/words/img_noun_filobus.jpg` |
| `voc_finestrino` | `img_noun_finestrino` | finestrino | vehicle window | `app/assets/media/words/img_noun_finestrino.jpg` |
| `voc_fischietto` | `img_noun_fischietto` | fischietto | whistle (official) | `app/assets/media/words/img_noun_fischietto.jpg` |
| `voc_fiume` | `img_noun_fiume` | fiume | river | `app/assets/media/words/img_noun_fiume.jpg` |
| `voc_foglia` | `img_noun_foglia` | foglia | leaf | `app/assets/media/words/img_noun_foglia.jpg` |
| `voc_fogliame` | `img_noun_fogliame` | fogliame | foliage, fallen leaves | `app/assets/media/words/img_noun_fogliame.jpg` |
| `voc_fondo` | `img_noun_fondo` | fondo | road surface | `app/assets/media/words/img_noun_fondo.jpg` |
| `voc_frana` | `img_noun_frana` | frana | landslide | `app/assets/media/words/img_noun_frana.jpg` |
| `voc_freno` | `img_noun_freno` | freno | brake | `app/assets/media/words/img_noun_freno.jpg` |
| `voc_fumo` | `img_noun_fumo` | fumo | smoke | `app/assets/media/words/img_noun_fumo.jpg` |
| `voc_fune` | `img_noun_fune` | fune | rope or cable | `app/assets/media/words/img_noun_fune.jpg` |
| `voc_fuoristrada` | `img_noun_fuoristrada` | fuoristrada | off-road vehicle | `app/assets/media/words/img_noun_fuoristrada.jpg` |
| `voc_furgone` | `img_noun_furgone` | furgone | van | `app/assets/media/words/img_noun_furgone.jpg` |
| `voc_gabbia` | `img_noun_gabbia` | gabbia | cage | `app/assets/media/words/img_noun_gabbia.jpg` |
| `voc_galleria` | `img_noun_galleria` | galleria | tunnel | `app/assets/media/words/img_noun_galleria.jpg` |
| `voc_gancio` | `img_noun_gancio` | gancio | hook or tow hitch | `app/assets/media/words/img_noun_gancio.jpg` |
| `voc_garage` | `img_noun_garage` | garage | car storage building | `app/assets/media/words/img_noun_garage.jpg` |
| `voc_gas` | `img_noun_gas` | gas | exhaust gases | `app/assets/media/words/img_noun_gas.jpg` |
| `voc_ghiaccio` | `img_noun_ghiaccio` | ghiaccio | ice | `app/assets/media/words/img_noun_ghiaccio.jpg` |
| `voc_giacca` | `img_noun_giacca` | giacca | jacket | `app/assets/media/words/img_noun_giacca.jpg` |
| `voc_giubbotto` | `img_noun_giubbotto` | giubbotto | jacket or vest | `app/assets/media/words/img_noun_giubbotto.jpg` |
| `voc_gomma` | `img_noun_gomma` | gomma | tyre or rubber | `app/assets/media/words/img_noun_gomma.jpg` |
| `voc_gonfiaggio` | `img_noun_gonfiaggio` | gonfiaggio | tyre inflation | `app/assets/media/words/img_noun_gonfiaggio.jpg` |
| `voc_grandine` | `img_noun_grandine` | grandine | hail | `app/assets/media/words/img_noun_grandine.jpg` |
| `voc_guanto` | `img_noun_guanto` | guanto | glove | `app/assets/media/words/img_noun_guanto.jpg` |
| `voc_guardrail` | `img_noun_guardrail` | guardrail | road safety barrier | `app/assets/media/words/img_noun_guardrail.jpg` |
| `voc_guida` | `img_noun_guida` | guida | driving | `app/assets/media/words/img_noun_guida.jpg` |
| `voc_guinzaglio` | `img_noun_guinzaglio` | guinzaglio | leash | `app/assets/media/words/img_noun_guinzaglio.jpg` |
| `voc_imbocco` | `img_noun_imbocco` | imbocco | road or tunnel entrance | `app/assets/media/words/img_noun_imbocco.jpg` |
| `voc_imbottitura` | `img_noun_imbottitura` | imbottitura | padding | `app/assets/media/words/img_noun_imbottitura.jpg` |
| `voc_incendio` | `img_noun_incendio` | incendio | fire | `app/assets/media/words/img_noun_incendio.jpg` |
| `voc_incidente` | `img_noun_incidente` | incidente | accident / crash | `app/assets/media/words/img_noun_incidente.jpg` |
| `voc_incrocio` | `img_noun_incrocio` | incrocio | intersection | `app/assets/media/words/img_noun_incrocio.jpg` |
| `voc_indicatore` | `img_noun_indicatore` | indicatore | turn signal / indicator | `app/assets/media/words/img_noun_indicatore.jpg` |
| `voc_infortunato` | `img_noun_infortunato` | infortunato | injured person/casualty | `app/assets/media/words/img_noun_infortunato.jpg` |
| `voc_ingorgo` | `img_noun_ingorgo` | ingorgo | traffic jam | `app/assets/media/words/img_noun_ingorgo.jpg` |
| `voc_ingresso` | `img_noun_ingresso` | ingresso | entrance or entry | `app/assets/media/words/img_noun_ingresso.jpg` |
| `voc_innaffiatrice` | `img_noun_innaffiatrice` | innaffiatrice | road-watering vehicle | `app/assets/media/words/img_noun_innaffiatrice.jpg` |
| `voc_inquinamento` | `img_noun_inquinamento` | inquinamento | pollution | `app/assets/media/words/img_noun_inquinamento.jpg` |
| `voc_interruttore` | `img_noun_interruttore` | interruttore | switch | `app/assets/media/words/img_noun_interruttore.jpg` |
| `voc_intersezione` | `img_noun_intersezione` | intersezione | intersection / junction | `app/assets/media/words/img_noun_intersezione.jpg` |
| `voc_inversione` | `img_noun_inversione` | inversione | U-turn / reversal | `app/assets/media/words/img_noun_inversione.jpg` |
| `voc_isola` | `img_noun_isola` | isola | traffic island | `app/assets/media/words/img_noun_isola.jpg` |
| `voc_lampada` | `img_noun_lampada` | lampada | lamp or bulb | `app/assets/media/words/img_noun_lampada.jpg` |
| `voc_lavoro` | `img_noun_lavoro` | lavoro | work; roadworks | `app/assets/media/words/img_noun_lavoro.jpg` |
| `voc_leva` | `img_noun_leva` | leva | lever, control stick | `app/assets/media/words/img_noun_leva.jpg` |
| `voc_linea` | `img_noun_linea` | linea | road line or marking | `app/assets/media/words/img_noun_linea.jpg` |
| `voc_luce` | `img_noun_luce` | luce | light | `app/assets/media/words/img_noun_luce.jpg` |
| `voc_lunotto` | `img_noun_lunotto` | lunotto | rear window | `app/assets/media/words/img_noun_lunotto.jpg` |
| `voc_macchina` | `img_noun_macchina` | macchina | car or vehicle | `app/assets/media/words/img_noun_macchina.jpg` |
| `voc_mano` | `img_noun_mano` | mano | hand | `app/assets/media/words/img_noun_mano.jpg` |
| `voc_manubrio` | `img_noun_manubrio` | manubrio | handlebar | `app/assets/media/words/img_noun_manubrio.jpg` |
| `voc_marciapiede` | `img_noun_marciapiede` | marciapiede | pavement | `app/assets/media/words/img_noun_marciapiede.jpg` |
| `voc_margine` | `img_noun_margine` | margine | edge (of the road) | `app/assets/media/words/img_noun_margine.jpg` |
| `voc_marmitta` | `img_noun_marmitta` | marmitta | exhaust silencer/muffler | `app/assets/media/words/img_noun_marmitta.jpg` |
| `voc_martinetto` | `img_noun_martinetto` | martinetto | vehicle jack | `app/assets/media/words/img_noun_martinetto.jpg` |
| `voc_masso` | `img_noun_masso` | masso | large rock or boulder | `app/assets/media/words/img_noun_masso.jpg` |
| `voc_merce` | `img_noun_merce` | merce | goods or cargo | `app/assets/media/words/img_noun_merce.jpg` |
| `voc_minibus` | `img_noun_minibus` | minibus | passenger transport vehicle | `app/assets/media/words/img_noun_minibus.jpg` |
| `voc_montagna` | `img_noun_montagna` | montagna | mountain | `app/assets/media/words/img_noun_montagna.jpg` |
| `voc_moto` | `img_noun_moto` | moto | motorcycle or motion | `app/assets/media/words/img_noun_moto.jpg` |
| `voc_motociclo` | `img_noun_motociclo` | motociclo | motorcycle | `app/assets/media/words/img_noun_motociclo.jpg` |
| `voc_motore` | `img_noun_motore` | motore | engine / motor | `app/assets/media/words/img_noun_motore.jpg` |
| `voc_motoveicolo` | `img_noun_motoveicolo` | motoveicolo | motorcycle vehicle | `app/assets/media/words/img_noun_motoveicolo.jpg` |
| `voc_motrice` | `img_noun_motrice` | motrice | tractor unit, towing vehicle | `app/assets/media/words/img_noun_motrice.jpg` |
| `voc_nave` | `img_noun_nave` | nave | ship | `app/assets/media/words/img_noun_nave.jpg` |
| `voc_nebbia` | `img_noun_nebbia` | nebbia | fog | `app/assets/media/words/img_noun_nebbia.jpg` |
| `voc_neve` | `img_noun_neve` | neve | snow | `app/assets/media/words/img_noun_neve.jpg` |
| `voc_nevicata` | `img_noun_nevicata` | nevicata | snowfall | `app/assets/media/words/img_noun_nevicata.jpg` |
| `voc_notte` | `img_noun_notte` | notte | night | `app/assets/media/words/img_noun_notte.jpg` |
| `voc_occhiale` | `img_noun_occhiale` | occhiale | glasses or goggles | `app/assets/media/words/img_noun_occhiale.jpg` |
| `voc_officina` | `img_noun_officina` | officina | repair workshop/garage | `app/assets/media/words/img_noun_officina.jpg` |
| `voc_olio` | `img_noun_olio` | olio | oil | `app/assets/media/words/img_noun_olio.jpg` |
| `voc_operaio` | `img_noun_operaio` | operaio | worker, labourer | `app/assets/media/words/img_noun_operaio.jpg` |
| `voc_ostacolo` | `img_noun_ostacolo` | ostacolo | obstacle or obstruction | `app/assets/media/words/img_noun_ostacolo.jpg` |
| `voc_pala` | `img_noun_pala` | pala | shovel or blade | `app/assets/media/words/img_noun_pala.jpg` |
| `voc_paletto` | `img_noun_paletto` | paletto | small post/bollard | `app/assets/media/words/img_noun_paletto.jpg` |
| `voc_pallone` | `img_noun_pallone` | pallone | ball | `app/assets/media/words/img_noun_pallone.jpg` |
| `voc_parabrezza` | `img_noun_parabrezza` | parabrezza | windscreen or windshield | `app/assets/media/words/img_noun_parabrezza.jpg` |
| `voc_parcheggio` | `img_noun_parcheggio` | parcheggio | parking area | `app/assets/media/words/img_noun_parcheggio.jpg` |
| `voc_passeggero` | `img_noun_passeggero` | passeggero | passenger | `app/assets/media/words/img_noun_passeggero.jpg` |
| `voc_passeggino` | `img_noun_passeggino` | passeggino | pushchair or stroller | `app/assets/media/words/img_noun_passeggino.jpg` |
| `voc_passo` | `img_noun_passo` | passo | driveway or access | `app/assets/media/words/img_noun_passo.jpg` |
| `voc_pavimentazione` | `img_noun_pavimentazione` | pavimentazione | road surface/pavement | `app/assets/media/words/img_noun_pavimentazione.jpg` |
| `voc_pedale` | `img_noun_pedale` | pedale | pedal | `app/assets/media/words/img_noun_pedale.jpg` |
| `voc_pedivella` | `img_noun_pedivella` | pedivella | crank or pedal lever | `app/assets/media/words/img_noun_pedivella.jpg` |
| `voc_pedone` | `img_noun_pedone` | pedone | pedestrian | `app/assets/media/words/img_noun_pedone.jpg` |
| `voc_pendenza` | `img_noun_pendenza` | pendenza | slope or gradient | `app/assets/media/words/img_noun_pendenza.jpg` |
| `voc_persona` | `img_noun_persona` | persona | person | `app/assets/media/words/img_noun_persona.jpg` |
| `voc_pietra` | `img_noun_pietra` | pietra | stone | `app/assets/media/words/img_noun_pietra.jpg` |
| `voc_pietrisco` | `img_noun_pietrisco` | pietrisco | loose gravel/crushed stone | `app/assets/media/words/img_noun_pietrisco.jpg` |
| `voc_pioggia` | `img_noun_pioggia` | pioggia | rain | `app/assets/media/words/img_noun_pioggia.jpg` |
| `voc_pista` | `img_noun_pista` | pista | track or path | `app/assets/media/words/img_noun_pista.jpg` |
| `voc_pneumatico` | `img_noun_pneumatico` | pneumatico | tyre | `app/assets/media/words/img_noun_pneumatico.jpg` |
| `voc_poggiatesta` | `img_noun_poggiatesta` | poggiatesta | head restraint/headrest | `app/assets/media/words/img_noun_poggiatesta.jpg` |
| `voc_polizia` | `img_noun_polizia` | polizia | police | `app/assets/media/words/img_noun_polizia.jpg` |
| `voc_ponte` | `img_noun_ponte` | ponte | bridge | `app/assets/media/words/img_noun_ponte.jpg` |
| `voc_porta` | `img_noun_porta` | porta | door | `app/assets/media/words/img_noun_porta.jpg` |
| `voc_portapacco` | `img_noun_portapacco` | portapacco | luggage rack | `app/assets/media/words/img_noun_portapacco.jpg` |
| `voc_portiera` | `img_noun_portiera` | portiera | vehicle door | `app/assets/media/words/img_noun_portiera.jpg` |
| `voc_posto` | `img_noun_posto` | posto | place or location | `app/assets/media/words/img_noun_posto.jpg` |
| `voc_pressione` | `img_noun_pressione` | pressione | pressure (tyre pressure) | `app/assets/media/words/img_noun_pressione.jpg` |
| `voc_proiettore` | `img_noun_proiettore` | proiettore | headlight | `app/assets/media/words/img_noun_proiettore.jpg` |
| `voc_quadriciclo` | `img_noun_quadriciclo` | quadriciclo | four-wheeled vehicle | `app/assets/media/words/img_noun_quadriciclo.jpg` |
| `voc_quadro` | `img_noun_quadro` | quadro | panel or dashboard | `app/assets/media/words/img_noun_quadro.jpg` |
| `voc_radiatore` | `img_noun_radiatore` | radiatore | engine radiator | `app/assets/media/words/img_noun_radiatore.jpg` |
| `voc_rampa` | `img_noun_rampa` | rampa | ramp or slip road | `app/assets/media/words/img_noun_rampa.jpg` |
| `voc_recinzione` | `img_noun_recinzione` | recinzione | fence or enclosure | `app/assets/media/words/img_noun_recinzione.jpg` |
| `voc_restringimento` | `img_noun_restringimento` | restringimento | narrowing | `app/assets/media/words/img_noun_restringimento.jpg` |
| `voc_retromarcia` | `img_noun_retromarcia` | retromarcia | reverse gear/reversing | `app/assets/media/words/img_noun_retromarcia.jpg` |
| `voc_ribaltamento` | `img_noun_ribaltamento` | ribaltamento | overturning or rollover | `app/assets/media/words/img_noun_ribaltamento.jpg` |
| `voc_rifornimento` | `img_noun_rifornimento` | rifornimento | refuelling or replenishment | `app/assets/media/words/img_noun_rifornimento.jpg` |
| `voc_rimorchio` | `img_noun_rimorchio` | rimorchio | trailer | `app/assets/media/words/img_noun_rimorchio.jpg` |
| `voc_ritenuta` | `img_noun_ritenuta` | ritenuta | restraint or device | `app/assets/media/words/img_noun_ritenuta.jpg` |
| `voc_rotaie` | `img_noun_rotaie` | rotaie | railway or tram rail | `app/assets/media/words/img_noun_rotaie.jpg` |
| `voc_rotatoria` | `img_noun_rotatoria` | rotatoria | roundabout | `app/assets/media/words/img_noun_rotatoria.jpg` |
| `voc_ruota` | `img_noun_ruota` | ruota | wheel | `app/assets/media/words/img_noun_ruota.jpg` |
| `voc_ruotino` | `img_noun_ruotino` | ruotino | temporary spare wheel | `app/assets/media/words/img_noun_ruotino.jpg` |
| `voc_salita` | `img_noun_salita` | salita | uphill slope | `app/assets/media/words/img_noun_salita.jpg` |
| `voc_sbandamento` | `img_noun_sbandamento` | sbandamento | loss of directional control | `app/assets/media/words/img_noun_sbandamento.jpg` |
| `voc_scarico` | `img_noun_scarico` | scarico | exhaust or unloading | `app/assets/media/words/img_noun_scarico.jpg` |
| `voc_schienale` | `img_noun_schienale` | schienale | seat backrest | `app/assets/media/words/img_noun_schienale.jpg` |
| `voc_scorta` | `img_noun_scorta` | scorta | spare or reserve | `app/assets/media/words/img_noun_scorta.jpg` |
| `voc_scuola` | `img_noun_scuola` | scuola | school | `app/assets/media/words/img_noun_scuola.jpg` |
| `voc_scuolabus` | `img_noun_scuolabus` | scuolabus | school bus | `app/assets/media/words/img_noun_scuolabus.jpg` |
| `voc_sedile` | `img_noun_sedile` | sedile | seat | `app/assets/media/words/img_noun_sedile.jpg` |
| `voc_seggiolino` | `img_noun_seggiolino` | seggiolino | child car seat | `app/assets/media/words/img_noun_seggiolino.jpg` |
| `voc_sella` | `img_noun_sella` | sella | motorcycle seat/saddle | `app/assets/media/words/img_noun_sella.jpg` |
| `voc_semaforo` | `img_noun_semaforo` | semaforo | traffic light | `app/assets/media/words/img_noun_semaforo.jpg` |
| `voc_semibarriere` | `img_noun_semibarriere` | semibarriere | half railway barriers | `app/assets/media/words/img_noun_semibarriere.jpg` |
| `voc_semirimorchio` | `img_noun_semirimorchio` | semirimorchio | semitrailer | `app/assets/media/words/img_noun_semirimorchio.jpg` |
| `voc_sidecar` | `img_noun_sidecar` | sidecar | motorcycle sidecar | `app/assets/media/words/img_noun_sidecar.jpg` |
| `voc_sinistra` | `img_noun_sinistra` | sinistra | left side / left | `app/assets/media/words/img_noun_sinistra.jpg` |
| `voc_soccorso` | `img_noun_soccorso` | soccorso | assistance or rescue | `app/assets/media/words/img_noun_soccorso.jpg` |
| `voc_sole` | `img_noun_sole` | sole | sun | `app/assets/media/words/img_noun_sole.jpg` |
| `voc_sorpasso` | `img_noun_sorpasso` | sorpasso | overtaking | `app/assets/media/words/img_noun_sorpasso.jpg` |
| `voc_sosta` | `img_noun_sosta` | sosta | parking (extended stop) | `app/assets/media/words/img_noun_sosta.jpg` |
| `voc_sottopassaggio` | `img_noun_sottopassaggio` | sottopassaggio | underpass | `app/assets/media/words/img_noun_sottopassaggio.jpg` |
| `voc_sovrappasso` | `img_noun_sovrappasso` | sovrappasso | overpass or overbridge | `app/assets/media/words/img_noun_sovrappasso.jpg` |
| `voc_specchietto` | `img_noun_specchietto` | specchietto | rear-view mirror | `app/assets/media/words/img_noun_specchietto.jpg` |
| `voc_specchio` | `img_noun_specchio` | specchio | mirror | `app/assets/media/words/img_noun_specchio.jpg` |
| `voc_spia` | `img_noun_spia` | spia | dashboard warning light | `app/assets/media/words/img_noun_spia.jpg` |
| `voc_sporgenza` | `img_noun_sporgenza` | sporgenza | projection or protrusion | `app/assets/media/words/img_noun_sporgenza.jpg` |
| `voc_sportello` | `img_noun_sportello` | sportello | door or flap | `app/assets/media/words/img_noun_sportello.jpg` |
| `voc_stallo` | `img_noun_stallo` | stallo | parking space/stall | `app/assets/media/words/img_noun_stallo.jpg` |
| `voc_stazione` | `img_noun_stazione` | stazione | station (e.g., service) | `app/assets/media/words/img_noun_stazione.jpg` |
| `voc_sterzo` | `img_noun_sterzo` | sterzo | steering system/wheel | `app/assets/media/words/img_noun_sterzo.jpg` |
| `voc_stivale` | `img_noun_stivale` | stivale | protective riding boot | `app/assets/media/words/img_noun_stivale.jpg` |
| `voc_strada` | `img_noun_strada` | strada | road | `app/assets/media/words/img_noun_strada.jpg` |
| `voc_strettoia` | `img_noun_strettoia` | strettoia | road narrowing | `app/assets/media/words/img_noun_strettoia.jpg` |
| `voc_striscia` | `img_noun_striscia` | striscia | road marking line | `app/assets/media/words/img_noun_striscia.jpg` |
| `voc_svincolo` | `img_noun_svincolo` | svincolo | interchange/junction/ramp | `app/assets/media/words/img_noun_svincolo.jpg` |
| `voc_svolta` | `img_noun_svolta` | svolta | turn (at a junction) | `app/assets/media/words/img_noun_svolta.jpg` |
| `voc_tamponamento` | `img_noun_tamponamento` | tamponamento | rear-end collision | `app/assets/media/words/img_noun_tamponamento.jpg` |
| `voc_tandem` | `img_noun_tandem` | tandem | tandem bicycle | `app/assets/media/words/img_noun_tandem.jpg` |
| `voc_telefono` | `img_noun_telefono` | telefono | telephone or mobile phone | `app/assets/media/words/img_noun_telefono.jpg` |
| `voc_telo` | `img_noun_telo` | telo | sheet or tarpaulin | `app/assets/media/words/img_noun_telo.jpg` |
| `voc_tetto` | `img_noun_tetto` | tetto | vehicle roof | `app/assets/media/words/img_noun_tetto.jpg` |
| `voc_tombino` | `img_noun_tombino` | tombino | drain or manhole cover | `app/assets/media/words/img_noun_tombino.jpg` |
| `voc_traffico` | `img_noun_traffico` | traffico | traffic | `app/assets/media/words/img_noun_traffico.jpg` |
| `voc_traforo` | `img_noun_traforo` | traforo | mountain tunnel | `app/assets/media/words/img_noun_traforo.jpg` |
| `voc_traghetto` | `img_noun_traghetto` | traghetto | ferry | `app/assets/media/words/img_noun_traghetto.jpg` |
| `voc_traino` | `img_noun_traino` | traino | towing; pulling | `app/assets/media/words/img_noun_traino.jpg` |
| `voc_tram` | `img_noun_tram` | tram | tram, streetcar | `app/assets/media/words/img_noun_tram.jpg` |
| `voc_tratto` | `img_noun_tratto` | tratto | stretch / section of road | `app/assets/media/words/img_noun_tratto.jpg` |
| `voc_trattore` | `img_noun_trattore` | trattore | tractor or tractor unit | `app/assets/media/words/img_noun_trattore.jpg` |
| `voc_trattrice` | `img_noun_trattrice` | trattrice | tractor or towing vehicle | `app/assets/media/words/img_noun_trattrice.jpg` |
| `voc_treno` | `img_noun_treno` | treno | train | `app/assets/media/words/img_noun_treno.jpg` |
| `voc_triciclo` | `img_noun_triciclo` | triciclo | three-wheeled vehicle | `app/assets/media/words/img_noun_triciclo.jpg` |
| `voc_urto` | `img_noun_urto` | urto | impact or collision | `app/assets/media/words/img_noun_urto.jpg` |
| `voc_usura` | `img_noun_usura` | usura | wear and deterioration | `app/assets/media/words/img_noun_usura.jpg` |
| `voc_vagone` | `img_noun_vagone` | vagone | railway carriage/wagon | `app/assets/media/words/img_noun_vagone.jpg` |
| `voc_veicolo` | `img_noun_veicolo` | veicolo | vehicle | `app/assets/media/words/img_noun_veicolo.jpg` |
| `voc_velocipede` | `img_noun_velocipede` | velocipede | cycle or pedal bike | `app/assets/media/words/img_noun_velocipede.jpg` |
| `voc_vento` | `img_noun_vento` | vento | wind | `app/assets/media/words/img_noun_vento.jpg` |
| `voc_vettura` | `img_noun_vettura` | vettura | car or passenger vehicle | `app/assets/media/words/img_noun_vettura.jpg` |
| `voc_viadotto` | `img_noun_viadotto` | viadotto | elevated road bridge | `app/assets/media/words/img_noun_viadotto.jpg` |
| `voc_vigile` | `img_noun_vigile` | vigile | traffic officer | `app/assets/media/words/img_noun_vigile.jpg` |
| `voc_visibilita` | `img_noun_visibilita` | visibilità | visibility | `app/assets/media/words/img_noun_visibilita.jpg` |
| `voc_visiera` | `img_noun_visiera` | visiera | helmet visor | `app/assets/media/words/img_noun_visiera.jpg` |
| `voc_volante` | `img_noun_volante` | volante | steering wheel | `app/assets/media/words/img_noun_volante.jpg` |
| `voc_accendere` | `img_verb_accendere` | accendere | to switch on / turn on | `app/assets/media/words/img_verb_accendere.jpg` |
| `voc_allacciare` | `img_verb_allacciare` | allacciare | to fasten, secure, buckle | `app/assets/media/words/img_verb_allacciare.jpg` |
| `voc_aprire` | `img_verb_aprire` | aprire | to open | `app/assets/media/words/img_verb_aprire.jpg` |
| `voc_arrestarsi` | `img_verb_arrestarsi` | arrestarsi | to come to a stop | `app/assets/media/words/img_verb_arrestarsi.jpg` |
| `voc_attraversare` | `img_verb_attraversare` | attraversare | to cross | `app/assets/media/words/img_verb_attraversare.jpg` |
| `voc_fermarsi` | `img_verb_fermarsi` | fermarsi | to stop | `app/assets/media/words/img_verb_fermarsi.jpg` |
| `voc_gonfiare` | `img_verb_gonfiare` | gonfiare | to inflate | `app/assets/media/words/img_verb_gonfiare.jpg` |
| `voc_guidare` | `img_verb_guidare` | guidare | to drive | `app/assets/media/words/img_verb_guidare.jpg` |
| `voc_immettersi` | `img_verb_immettersi` | immettersi | to enter traffic | `app/assets/media/words/img_verb_immettersi.jpg` |
| `voc_indossare` | `img_verb_indossare` | indossare | to wear or put on | `app/assets/media/words/img_verb_indossare.jpg` |
| `voc_parcheggiare` | `img_verb_parcheggiare` | parcheggiare | to park | `app/assets/media/words/img_verb_parcheggiare.jpg` |
| `voc_precedere` | `img_verb_precedere` | precedere | to go before / be ahead of | `app/assets/media/words/img_verb_precedere.jpg` |
| `voc_premere` | `img_verb_premere` | premere | to press | `app/assets/media/words/img_verb_premere.jpg` |
| `voc_scendere` | `img_verb_scendere` | scendere | to get out/descend | `app/assets/media/words/img_verb_scendere.jpg` |
| `voc_sgombraneve` | `img_verb_sgombraneve` | sgombraneve | snowplough | `app/assets/media/words/img_verb_sgombraneve.jpg` |
| `voc_sorpassare` | `img_verb_sorpassare` | sorpassare | to overtake | `app/assets/media/words/img_verb_sorpassare.jpg` |
| `voc_sostare` | `img_verb_sostare` | sostare | to park and remain parked | `app/assets/media/words/img_verb_sostare.jpg` |
| `voc_spingere` | `img_verb_spingere` | spingere | to push, shove, propel | `app/assets/media/words/img_verb_spingere.jpg` |
| `voc_sporgere` | `img_verb_sporgere` | sporgere | to protrude, stick out | `app/assets/media/words/img_verb_sporgere.jpg` |
| `voc_svoltare` | `img_verb_svoltare` | svoltare | to turn | `app/assets/media/words/img_verb_svoltare.jpg` |
| `voc_trainare` | `img_verb_trainare` | trainare | to tow | `app/assets/media/words/img_verb_trainare.jpg` |
| `voc_trasportare` | `img_verb_trasportare` | trasportare | to carry / transport | `app/assets/media/words/img_verb_trasportare.jpg` |

## Approved pictures waiting for future lessons (23 unmatched)

| Image ID | Lemma (IT) | POS | Meaning (EN) |
|---|---|---|---|
| `img_adj_conducente` | conducente | adj | driver; likely a noun tagged as an adjective |
| `img_adj_trainanto` | trainanto | adj | towing; correction requires source context |
| `img_adv_abbagliante` | abbagliante | adv | high-beam; usually an adjective describing headlights |
| `img_adv_lampeggiante` | lampeggiante | adv | flashing or intermittently lit |
| `img_noun_abbagliante` | abbagliante | noun | high-beam headlight |
| `img_noun_anteriore` | anteriore | noun | front part |
| `img_noun_appendice` | appendice | noun | appendage; used for a small utility trailer |
| `img_noun_attraversamento` | attraversamento | noun | crossing |
| `img_noun_banchina_2` | banchina | noun | road shoulder |
| `img_noun_fila_2` | fila | noun | queue or line |
| `img_noun_forato` | forato | noun | punctured; likely an adjective tagged as a noun |
| `img_noun_giallo` | giallo | noun | yellow or amber |
| `img_noun_motociclisto` | motociclisto | noun | motorcyclist |
| `img_noun_pedonale` | pedonale | noun | pedestrian-related; likely a tagging error |
| `img_noun_posteriore` | posteriore | noun | rear part of a vehicle |
| `img_noun_pozzanghere` | pozzanghere | noun | puddle |
| `img_noun_retrovisore` | retrovisore | noun | rear-view mirror |
| `img_noun_rettilineo` | rettilineo | noun | straight section of road |
| `img_noun_rosso` | rosso | noun | red |
| `img_noun_strettoia_2` | strettoia | noun | road narrowing |
| `img_noun_tornante` | tornante | noun | hairpin bend |
| `img_noun_verde` | verde | noun | green |
| `img_verb_veicolo` | veicolo | verb | vehicle; likely a noun tagged as a verb |
