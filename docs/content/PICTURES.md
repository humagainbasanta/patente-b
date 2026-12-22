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

## Bundled vocabulary pictures (64 matched · 2.19 MB)

| Concept ID | Image ID | Lemma (IT) | Meaning (EN) | Asset |
|---|---|---|---|---|
| `voc_abitato` | `img_adj_abitato` | abitato | built-up / inhabited | `app/assets/media/words/img_adj_abitato.jpg` |
| `voc_bianco` | `img_adj_bianco` | bianco | white | `app/assets/media/words/img_adj_bianco.jpg` |
| `voc_destro` | `img_adj_destro` | destro | right-hand | `app/assets/media/words/img_adj_destro.jpg` |
| `voc_extraurbano` | `img_adj_extraurbano` | extraurbano | outside a built-up area / extra-urban | `app/assets/media/words/img_adj_extraurbano.jpg` |
| `voc_fermo` | `img_adj_fermo` | fermo | stationary / stopped | `app/assets/media/words/img_adj_fermo.jpg` |
| `voc_giallo` | `img_adj_giallo` | giallo | yellow / amber | `app/assets/media/words/img_adj_giallo.jpg` |
| `voc_pedonale` | `img_adj_pedonale` | pedonale | pedestrian / for pedestrians | `app/assets/media/words/img_adj_pedonale.jpg` |
| `voc_rosso` | `img_adj_rosso` | rosso | red | `app/assets/media/words/img_adj_rosso.jpg` |
| `voc_urbano` | `img_adj_urbano` | urbano | urban / inside a town | `app/assets/media/words/img_adj_urbano.jpg` |
| `voc_verde` | `img_adj_verde` | verde | green | `app/assets/media/words/img_adj_verde.jpg` |
| `voc_autobus` | `img_noun_autobus` | autobus | bus | `app/assets/media/words/img_noun_autobus.jpg` |
| `voc_autocarro` | `img_noun_autocarro` | autocarro | truck | `app/assets/media/words/img_noun_autocarro.jpg` |
| `voc_autostrada` | `img_noun_autostrada` | autostrada | motorway | `app/assets/media/words/img_noun_autostrada.jpg` |
| `voc_autoveicolo` | `img_noun_autoveicolo` | autoveicolo | motor vehicle (4+ wheels) | `app/assets/media/words/img_noun_autoveicolo.jpg` |
| `voc_autovettura` | `img_noun_autovettura` | autovettura | passenger car | `app/assets/media/words/img_noun_autovettura.jpg` |
| `voc_bicicletta` | `img_noun_bicicletta` | bicicletta | bicycle | `app/assets/media/words/img_noun_bicicletta.jpg` |
| `voc_binario` | `img_noun_binario` | binario | railway or tram track | `app/assets/media/words/img_noun_binario.jpg` |
| `voc_carico` | `img_noun_carico` | carico | load / cargo | `app/assets/media/words/img_noun_carico.jpg` |
| `voc_centro` | `img_noun_centro` | centro | centre / town centre | `app/assets/media/words/img_noun_centro.jpg` |
| `voc_ciclomotore` | `img_noun_ciclomotore` | ciclomotore | moped | `app/assets/media/words/img_noun_ciclomotore.jpg` |
| `voc_conducente` | `img_noun_conducente` | conducente | driver | `app/assets/media/words/img_noun_conducente.jpg` |
| `voc_corsia` | `img_noun_corsia` | corsia | traffic lane | `app/assets/media/words/img_noun_corsia.jpg` |
| `voc_curva` | `img_noun_curva` | curva | bend | `app/assets/media/words/img_noun_curva.jpg` |
| `voc_delineatore` | `img_noun_delineatore` | delineatore | road delineator / guide post | `app/assets/media/words/img_noun_delineatore.jpg` |
| `voc_destra` | `img_noun_destra` | destra | right side / right | `app/assets/media/words/img_noun_destra.jpg` |
| `voc_freno` | `img_noun_freno` | freno | brake | `app/assets/media/words/img_noun_freno.jpg` |
| `voc_guida` | `img_noun_guida` | guida | driving | `app/assets/media/words/img_noun_guida.jpg` |
| `voc_incidente` | `img_noun_incidente` | incidente | accident / crash | `app/assets/media/words/img_noun_incidente.jpg` |
| `voc_incrocio` | `img_noun_incrocio` | incrocio | intersection | `app/assets/media/words/img_noun_incrocio.jpg` |
| `voc_indicatore` | `img_noun_indicatore` | indicatore | turn signal / indicator | `app/assets/media/words/img_noun_indicatore.jpg` |
| `voc_intersezione` | `img_noun_intersezione` | intersezione | intersection / junction | `app/assets/media/words/img_noun_intersezione.jpg` |
| `voc_luce` | `img_noun_luce` | luce | light | `app/assets/media/words/img_noun_luce.jpg` |
| `voc_margine` | `img_noun_margine` | margine | edge (of the road) | `app/assets/media/words/img_noun_margine.jpg` |
| `voc_motociclo` | `img_noun_motociclo` | motociclo | motorcycle | `app/assets/media/words/img_noun_motociclo.jpg` |
| `voc_motore` | `img_noun_motore` | motore | engine / motor | `app/assets/media/words/img_noun_motore.jpg` |
| `voc_parcheggio` | `img_noun_parcheggio` | parcheggio | parking area | `app/assets/media/words/img_noun_parcheggio.jpg` |
| `voc_passeggero` | `img_noun_passeggero` | passeggero | passenger | `app/assets/media/words/img_noun_passeggero.jpg` |
| `voc_pedone` | `img_noun_pedone` | pedone | pedestrian | `app/assets/media/words/img_noun_pedone.jpg` |
| `voc_persona` | `img_noun_persona` | persona | person | `app/assets/media/words/img_noun_persona.jpg` |
| `voc_pneumatico` | `img_noun_pneumatico` | pneumatico | tyre | `app/assets/media/words/img_noun_pneumatico.jpg` |
| `voc_rimorchio` | `img_noun_rimorchio` | rimorchio | trailer | `app/assets/media/words/img_noun_rimorchio.jpg` |
| `voc_ruota` | `img_noun_ruota` | ruota | wheel | `app/assets/media/words/img_noun_ruota.jpg` |
| `voc_semaforo` | `img_noun_semaforo` | semaforo | traffic light | `app/assets/media/words/img_noun_semaforo.jpg` |
| `voc_sinistra` | `img_noun_sinistra` | sinistra | left side / left | `app/assets/media/words/img_noun_sinistra.jpg` |
| `voc_sorpasso` | `img_noun_sorpasso` | sorpasso | overtaking | `app/assets/media/words/img_noun_sorpasso.jpg` |
| `voc_sosta` | `img_noun_sosta` | sosta | parking (extended stop) | `app/assets/media/words/img_noun_sosta.jpg` |
| `voc_spia` | `img_noun_spia` | spia | dashboard warning light | `app/assets/media/words/img_noun_spia.jpg` |
| `voc_strada` | `img_noun_strada` | strada | road | `app/assets/media/words/img_noun_strada.jpg` |
| `voc_striscia` | `img_noun_striscia` | striscia | road marking line | `app/assets/media/words/img_noun_striscia.jpg` |
| `voc_svolta` | `img_noun_svolta` | svolta | turn (at a junction) | `app/assets/media/words/img_noun_svolta.jpg` |
| `voc_traffico` | `img_noun_traffico` | traffico | traffic | `app/assets/media/words/img_noun_traffico.jpg` |
| `voc_tratto` | `img_noun_tratto` | tratto | stretch / section of road | `app/assets/media/words/img_noun_tratto.jpg` |
| `voc_veicolo` | `img_noun_veicolo` | veicolo | vehicle | `app/assets/media/words/img_noun_veicolo.jpg` |
| `voc_visibilita` | `img_noun_visibilita` | visibilità | visibility | `app/assets/media/words/img_noun_visibilita.jpg` |
| `voc_accendere` | `img_verb_accendere` | accendere | to switch on / turn on | `app/assets/media/words/img_verb_accendere.jpg` |
| `voc_arrestarsi` | `img_verb_arrestarsi` | arrestarsi | to come to a stop | `app/assets/media/words/img_verb_arrestarsi.jpg` |
| `voc_attraversare` | `img_verb_attraversare` | attraversare | to cross | `app/assets/media/words/img_verb_attraversare.jpg` |
| `voc_fermarsi` | `img_verb_fermarsi` | fermarsi | to stop | `app/assets/media/words/img_verb_fermarsi.jpg` |
| `voc_guidare` | `img_verb_guidare` | guidare | to drive | `app/assets/media/words/img_verb_guidare.jpg` |
| `voc_precedere` | `img_verb_precedere` | precedere | to go before / be ahead of | `app/assets/media/words/img_verb_precedere.jpg` |
| `voc_sorpassare` | `img_verb_sorpassare` | sorpassare | to overtake | `app/assets/media/words/img_verb_sorpassare.jpg` |
| `voc_svoltare` | `img_verb_svoltare` | svoltare | to turn | `app/assets/media/words/img_verb_svoltare.jpg` |
| `voc_trainare` | `img_verb_trainare` | trainare | to tow | `app/assets/media/words/img_verb_trainare.jpg` |
| `voc_trasportare` | `img_verb_trasportare` | trasportare | to carry / transport | `app/assets/media/words/img_verb_trasportare.jpg` |
