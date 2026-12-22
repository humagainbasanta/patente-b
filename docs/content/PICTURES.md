# Vocabulary Word Pictures — Model, Licence & Import (IMG-002)

Vocabulary illustrations under `app/assets/media/words/` are original flat vector-style illustrations of general road and driving vocabulary (never traffic signs).

## Generator & Licence

- **Model**: FLUX.2 klein 4B (running locally on the owner’s Mac)
- **Licence**: Apache-2.0 model, locally generated original artwork; each bundled image was individually reviewed and approved by the product owner.
- **Dimensions**: Resized to 512 px (`sips -Z 512`).
- **Policy**: Traffic signs are never AI-generated; real road signs come exclusively from Wikimedia Commons (see `docs/content/SIGNS.md`).

## Re-running the importer

```bash
cd tools/content
dart run bin/import_pictures.dart
dart run bin/build_pack.dart
```

## Bundled vocabulary pictures (64 matched · 12.71 MB)

| Concept ID | Image ID | Lemma (IT) | Meaning (EN) | Asset |
|---|---|---|---|---|
| `voc_abitato` | `img_adj_abitato` | abitato | built-up / inhabited | `app/assets/media/words/img_adj_abitato.png` |
| `voc_bianco` | `img_adj_bianco` | bianco | white | `app/assets/media/words/img_adj_bianco.png` |
| `voc_destro` | `img_adj_destro` | destro | right-hand | `app/assets/media/words/img_adj_destro.png` |
| `voc_extraurbano` | `img_adj_extraurbano` | extraurbano | outside a built-up area / extra-urban | `app/assets/media/words/img_adj_extraurbano.png` |
| `voc_fermo` | `img_adj_fermo` | fermo | stationary / stopped | `app/assets/media/words/img_adj_fermo.png` |
| `voc_giallo` | `img_adj_giallo` | giallo | yellow / amber | `app/assets/media/words/img_adj_giallo.png` |
| `voc_pedonale` | `img_adj_pedonale` | pedonale | pedestrian / for pedestrians | `app/assets/media/words/img_adj_pedonale.png` |
| `voc_rosso` | `img_adj_rosso` | rosso | red | `app/assets/media/words/img_adj_rosso.png` |
| `voc_urbano` | `img_adj_urbano` | urbano | urban / inside a town | `app/assets/media/words/img_adj_urbano.png` |
| `voc_verde` | `img_adj_verde` | verde | green | `app/assets/media/words/img_adj_verde.png` |
| `voc_autobus` | `img_noun_autobus` | autobus | bus | `app/assets/media/words/img_noun_autobus.png` |
| `voc_autocarro` | `img_noun_autocarro` | autocarro | truck | `app/assets/media/words/img_noun_autocarro.png` |
| `voc_autostrada` | `img_noun_autostrada` | autostrada | motorway | `app/assets/media/words/img_noun_autostrada.png` |
| `voc_autoveicolo` | `img_noun_autoveicolo` | autoveicolo | motor vehicle (4+ wheels) | `app/assets/media/words/img_noun_autoveicolo.png` |
| `voc_autovettura` | `img_noun_autovettura` | autovettura | passenger car | `app/assets/media/words/img_noun_autovettura.png` |
| `voc_bicicletta` | `img_noun_bicicletta` | bicicletta | bicycle | `app/assets/media/words/img_noun_bicicletta.png` |
| `voc_binario` | `img_noun_binario` | binario | railway or tram track | `app/assets/media/words/img_noun_binario.png` |
| `voc_carico` | `img_noun_carico` | carico | load / cargo | `app/assets/media/words/img_noun_carico.png` |
| `voc_centro` | `img_noun_centro` | centro | centre / town centre | `app/assets/media/words/img_noun_centro.png` |
| `voc_ciclomotore` | `img_noun_ciclomotore` | ciclomotore | moped | `app/assets/media/words/img_noun_ciclomotore.png` |
| `voc_conducente` | `img_noun_conducente` | conducente | driver | `app/assets/media/words/img_noun_conducente.png` |
| `voc_corsia` | `img_noun_corsia` | corsia | traffic lane | `app/assets/media/words/img_noun_corsia.png` |
| `voc_curva` | `img_noun_curva` | curva | bend | `app/assets/media/words/img_noun_curva.png` |
| `voc_delineatore` | `img_noun_delineatore` | delineatore | road delineator / guide post | `app/assets/media/words/img_noun_delineatore.png` |
| `voc_destra` | `img_noun_destra` | destra | right side / right | `app/assets/media/words/img_noun_destra.png` |
| `voc_freno` | `img_noun_freno` | freno | brake | `app/assets/media/words/img_noun_freno.png` |
| `voc_guida` | `img_noun_guida` | guida | driving | `app/assets/media/words/img_noun_guida.png` |
| `voc_incidente` | `img_noun_incidente` | incidente | accident / crash | `app/assets/media/words/img_noun_incidente.png` |
| `voc_incrocio` | `img_noun_incrocio` | incrocio | intersection | `app/assets/media/words/img_noun_incrocio.png` |
| `voc_indicatore` | `img_noun_indicatore` | indicatore | turn signal / indicator | `app/assets/media/words/img_noun_indicatore.png` |
| `voc_intersezione` | `img_noun_intersezione` | intersezione | intersection / junction | `app/assets/media/words/img_noun_intersezione.png` |
| `voc_luce` | `img_noun_luce` | luce | light | `app/assets/media/words/img_noun_luce.png` |
| `voc_margine` | `img_noun_margine` | margine | edge (of the road) | `app/assets/media/words/img_noun_margine.png` |
| `voc_motociclo` | `img_noun_motociclo` | motociclo | motorcycle | `app/assets/media/words/img_noun_motociclo.png` |
| `voc_motore` | `img_noun_motore` | motore | engine / motor | `app/assets/media/words/img_noun_motore.png` |
| `voc_parcheggio` | `img_noun_parcheggio` | parcheggio | parking area | `app/assets/media/words/img_noun_parcheggio.png` |
| `voc_passeggero` | `img_noun_passeggero` | passeggero | passenger | `app/assets/media/words/img_noun_passeggero.png` |
| `voc_pedone` | `img_noun_pedone` | pedone | pedestrian | `app/assets/media/words/img_noun_pedone.png` |
| `voc_persona` | `img_noun_persona` | persona | person | `app/assets/media/words/img_noun_persona.png` |
| `voc_pneumatico` | `img_noun_pneumatico` | pneumatico | tyre | `app/assets/media/words/img_noun_pneumatico.png` |
| `voc_rimorchio` | `img_noun_rimorchio` | rimorchio | trailer | `app/assets/media/words/img_noun_rimorchio.png` |
| `voc_ruota` | `img_noun_ruota` | ruota | wheel | `app/assets/media/words/img_noun_ruota.png` |
| `voc_semaforo` | `img_noun_semaforo` | semaforo | traffic light | `app/assets/media/words/img_noun_semaforo.png` |
| `voc_sinistra` | `img_noun_sinistra` | sinistra | left side / left | `app/assets/media/words/img_noun_sinistra.png` |
| `voc_sorpasso` | `img_noun_sorpasso` | sorpasso | overtaking | `app/assets/media/words/img_noun_sorpasso.png` |
| `voc_sosta` | `img_noun_sosta` | sosta | parking (extended stop) | `app/assets/media/words/img_noun_sosta.png` |
| `voc_spia` | `img_noun_spia` | spia | dashboard warning light | `app/assets/media/words/img_noun_spia.png` |
| `voc_strada` | `img_noun_strada` | strada | road | `app/assets/media/words/img_noun_strada.png` |
| `voc_striscia` | `img_noun_striscia` | striscia | road marking line | `app/assets/media/words/img_noun_striscia.png` |
| `voc_svolta` | `img_noun_svolta` | svolta | turn (at a junction) | `app/assets/media/words/img_noun_svolta.png` |
| `voc_traffico` | `img_noun_traffico` | traffico | traffic | `app/assets/media/words/img_noun_traffico.png` |
| `voc_tratto` | `img_noun_tratto` | tratto | stretch / section of road | `app/assets/media/words/img_noun_tratto.png` |
| `voc_veicolo` | `img_noun_veicolo` | veicolo | vehicle | `app/assets/media/words/img_noun_veicolo.png` |
| `voc_visibilita` | `img_noun_visibilita` | visibilità | visibility | `app/assets/media/words/img_noun_visibilita.png` |
| `voc_accendere` | `img_verb_accendere` | accendere | to switch on / turn on | `app/assets/media/words/img_verb_accendere.png` |
| `voc_arrestarsi` | `img_verb_arrestarsi` | arrestarsi | to come to a stop | `app/assets/media/words/img_verb_arrestarsi.png` |
| `voc_attraversare` | `img_verb_attraversare` | attraversare | to cross | `app/assets/media/words/img_verb_attraversare.png` |
| `voc_fermarsi` | `img_verb_fermarsi` | fermarsi | to stop | `app/assets/media/words/img_verb_fermarsi.png` |
| `voc_guidare` | `img_verb_guidare` | guidare | to drive | `app/assets/media/words/img_verb_guidare.png` |
| `voc_precedere` | `img_verb_precedere` | precedere | to go before / be ahead of | `app/assets/media/words/img_verb_precedere.png` |
| `voc_sorpassare` | `img_verb_sorpassare` | sorpassare | to overtake | `app/assets/media/words/img_verb_sorpassare.png` |
| `voc_svoltare` | `img_verb_svoltare` | svoltare | to turn | `app/assets/media/words/img_verb_svoltare.png` |
| `voc_trainare` | `img_verb_trainare` | trainare | to tow | `app/assets/media/words/img_verb_trainare.png` |
| `voc_trasportare` | `img_verb_trasportare` | trasportare | to carry / transport | `app/assets/media/words/img_verb_trasportare.png` |
