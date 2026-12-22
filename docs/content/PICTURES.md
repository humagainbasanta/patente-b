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

## Bundled vocabulary pictures (25 matched · 4.92 MB)

| Concept ID | Image ID | Lemma (IT) | Meaning (EN) | Asset |
|---|---|---|---|---|
| `voc_autobus` | `img_noun_autobus` | autobus | bus | `app/assets/media/words/img_noun_autobus.png` |
| `voc_autocarro` | `img_noun_autocarro` | autocarro | truck | `app/assets/media/words/img_noun_autocarro.png` |
| `voc_autostrada` | `img_noun_autostrada` | autostrada | motorway | `app/assets/media/words/img_noun_autostrada.png` |
| `voc_carico` | `img_noun_carico` | carico | load / cargo | `app/assets/media/words/img_noun_carico.png` |
| `voc_conducente` | `img_noun_conducente` | conducente | driver | `app/assets/media/words/img_noun_conducente.png` |
| `voc_corsia` | `img_noun_corsia` | corsia | traffic lane | `app/assets/media/words/img_noun_corsia.png` |
| `voc_curva` | `img_noun_curva` | curva | bend | `app/assets/media/words/img_noun_curva.png` |
| `voc_destra` | `img_noun_destra` | destra | right side / right | `app/assets/media/words/img_noun_destra.png` |
| `voc_incidente` | `img_noun_incidente` | incidente | accident / crash | `app/assets/media/words/img_noun_incidente.png` |
| `voc_incrocio` | `img_noun_incrocio` | incrocio | intersection | `app/assets/media/words/img_noun_incrocio.png` |
| `voc_luce` | `img_noun_luce` | luce | light | `app/assets/media/words/img_noun_luce.png` |
| `voc_motore` | `img_noun_motore` | motore | engine / motor | `app/assets/media/words/img_noun_motore.png` |
| `voc_pneumatico` | `img_noun_pneumatico` | pneumatico | tyre | `app/assets/media/words/img_noun_pneumatico.png` |
| `voc_semaforo` | `img_noun_semaforo` | semaforo | traffic light | `app/assets/media/words/img_noun_semaforo.png` |
| `voc_sorpasso` | `img_noun_sorpasso` | sorpasso | overtaking | `app/assets/media/words/img_noun_sorpasso.png` |
| `voc_sosta` | `img_noun_sosta` | sosta | parking (extended stop) | `app/assets/media/words/img_noun_sosta.png` |
| `voc_strada` | `img_noun_strada` | strada | road | `app/assets/media/words/img_noun_strada.png` |
| `voc_striscia` | `img_noun_striscia` | striscia | road marking line | `app/assets/media/words/img_noun_striscia.png` |
| `voc_veicolo` | `img_noun_veicolo` | veicolo | vehicle | `app/assets/media/words/img_noun_veicolo.png` |
| `voc_accendere` | `img_verb_accendere` | accendere | to switch on / turn on | `app/assets/media/words/img_verb_accendere.png` |
| `voc_attraversare` | `img_verb_attraversare` | attraversare | to cross | `app/assets/media/words/img_verb_attraversare.png` |
| `voc_fermarsi` | `img_verb_fermarsi` | fermarsi | to stop | `app/assets/media/words/img_verb_fermarsi.png` |
| `voc_guidare` | `img_verb_guidare` | guidare | to drive | `app/assets/media/words/img_verb_guidare.png` |
| `voc_sorpassare` | `img_verb_sorpassare` | sorpassare | to overtake | `app/assets/media/words/img_verb_sorpassare.png` |
| `voc_svoltare` | `img_verb_svoltare` | svoltare | to turn | `app/assets/media/words/img_verb_svoltare.png` |

## Approved pictures waiting for future lessons (22 unmatched)

| Image ID | Lemma (IT) | POS | Meaning (EN) |
|---|---|---|---|
| `img_adj_abitato` | abitato | adj | built-up or inhabited |
| `img_adj_bianco` | bianco | adj | white |
| `img_adj_extraurbano` | extraurbano | adj | outside a built-up area |
| `img_adj_giallo` | giallo | adj | yellow or amber |
| `img_adj_pedonale` | pedonale | adj | pedestrian; for pedestrians |
| `img_adj_rosso` | rosso | adj | red |
| `img_adj_urbano` | urbano | adj | urban; within a town or city |
| `img_noun_autoveicolo` | autoveicolo | noun | motor vehicle, generally with at least four wheels |
| `img_noun_autovettura` | autovettura | noun | passenger car |
| `img_noun_centro` | centro | noun | centre or middle |
| `img_noun_ciclomotore` | ciclomotore | noun | moped |
| `img_noun_delineatore` | delineatore | noun | road delineator or guide post |
| `img_noun_guida` | guida | noun | driving |
| `img_noun_motociclo` | motociclo | noun | motorcycle |
| `img_noun_persona` | persona | noun | person |
| `img_noun_rimorchio` | rimorchio | noun | trailer |
| `img_noun_ruota` | ruota | noun | wheel |
| `img_noun_traffico` | traffico | noun | traffic |
| `img_noun_tratto` | tratto | noun | stretch or section of road |
| `img_noun_visibilita` | visibilità | noun | visibility; how far one can see |
| `img_verb_arrestarsi` | arrestarsi | verb | to come to a stop |
| `img_verb_precedere` | precedere | verb | to go before or be ahead of |
