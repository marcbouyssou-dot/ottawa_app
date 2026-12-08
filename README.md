# Ottawa V2 · Recette

Application Flutter du dépôt [ottawa_app](https://github.com/marcbouyssou-dot/ottawa_app), reprise depuis le [commit Netlify de production](https://github.com/marcbouyssou-dot/ottawa_app/commit/0caafb27181eb0c3d723b1c3e072506b616154c5). Le clone local historique se trouve dans `~/PROJETS_IA/APPS_FLUTTER/ottawa_app`. La copie du Bureau correspondait à une archive sans historique. Netlify construit le site `ottawascore` depuis `main` avec `scripts/netlify-build.sh`, publie `build/web` et redirige les routes vers `index.html`. La recette est réservée aux données fictives jusqu’à validation clinique humaine. [Ouvrir la recette Netlify](https://recette-ottawa-v2--ottawascore.netlify.app/)

## Recette locale

Flutter 3.50.2, Python 3 et un navigateur suffisent.

```sh
flutter pub get
flutter analyze
flutter test
bash scripts/build-web.sh
python3 -m http.server 8080 --bind 127.0.0.1 --directory build/web
```

Ouvrir `http://localhost:8080`. L’examen compact conserve ses commandes sur un écran de 390 × 780 px logiques au réglage de texte standard. Le défilement reste disponible sur les écrans plus petits et avec un texte agrandi. La première ouverture en ligne installe le cache PWA. La saisie est tenue en mémoire et disparaît au rechargement. Le PDF reste un document d’orientation. Le parcours MSSanté remet le fichier ou le texte au professionnel, qui vérifie le destinataire et envoie le message dans sa propre messagerie. [Agence du Numérique en Santé](https://esante.gouv.fr/produits-services/echange-donnees-sante/mssante)

## Références graphiques

Mes Km fournit directement Inter, le bleu `#1D5BD8`, les surfaces `#FBFCFE` et `#111318`, les bordures à 1 px et les rayons de 12 et 16 px. Les fichiers sources sont `~/PROJETS_IA/appli-km/lib/theme/tokens.dart` et `app_theme.dart`. Fragilité fournit le dégradé `#F5FAFF → #E6F2FA`, le rayon de 28 px et la composition centrée du démarrage, relevés dans `fragilite_flutter/lib/theme/app_theme.dart`, `lib/widgets/glass_card.dart` et la page de démarrage publiée. Le pictogramme Ottawa reprend le cadre de 7 px et le trait anatomique de 6 px à 180 px de l’icône Mes Km. Les pictogrammes de territoire restent des tracés Ottawa. [Mes Km](https://meskm.netlify.app/) · [Fragilité](https://fragilite-flutter.netlify.app/)

## Règles cliniques de la recette

| Territoire | Population et délai retenus | Critères |
|---|---|---|
| Cheville | Adulte, traumatisme aigu, première évaluation dans les 10 jours | Douleur en zone malléolaire et au moins un des trois critères. Douleur osseuse à la pointe ou sur les 6 cm distaux du bord postérieur de la malléole latérale ou médiale. Incapacité à faire quatre pas aux deux moments. |
| Médio-pied | Adulte, traumatisme aigu, première évaluation dans les 10 jours | Douleur au médio-pied et au moins un des trois critères. Douleur osseuse à la base du 5ᵉ métatarsien ou sur le naviculaire. Incapacité à faire quatre pas aux deux moments. |
| Genou | Adulte, traumatisme aigu dans les 7 jours | Un des cinq critères suffit. Âge ≥ 55 ans, douleur osseuse isolée de la patella, douleur de la tête fibulaire, flexion à 90° impossible, incapacité à faire quatre pas aux deux moments. |

Les quatre pas correspondent à deux mises en charge par jambe, avec ou sans boiterie. Les réponses décrivent l’appui juste après le traumatisme et à l’examen. Une possibilité documentée à l’un des deux moments écarte ce critère. L’orientation clinique indépendante est vérifiée en premier, puis les conditions d’application et les exclusions. Une donnée manquante bloque la conclusion si elle peut changer le résultat. La localisation doit être renseignée pour la cheville et le médio-pied. Un résultat négatif reste limité au territoire testé. Consignes et exclusions sont accessibles sur l’écran d’examen. [Stiell et al., cheville et pied](https://pubmed.ncbi.nlm.nih.gov/8433468/) · [OPS, cadre cheville et pied](https://recursos.opas.org.br/en/tools/ottawa-ankle-rules) · [Stiell et al., genou](https://pubmed.ncbi.nlm.nih.gov/8594242/) · [HAS, genou](https://www.has-sante.fr/upload/docs/application/pdf/2022-06/app_445_fiche_imagerie_gonalgie_post_trauma_mel.pdf#page=5)

Le périmètre implémenté reste adulte. La HAS étend l’usage à partir de 5 ans pour la cheville après torsion, avec des grades de recommandation distincts par âge. Les résultats pédiatriques publiés pour le genou sont à examiner dans un parcours dédié. Après torsion de cheville avec Ottawa positif, la synthèse signale l’évaluation complémentaire par Bernois et diapason 128 Hz prévue par la HAS. Aucune prescription n’est générée. [HAS, cheville](https://www.has-sante.fr/upload/docs/application/pdf/2025-05/_reco475_entorse_cheville_recommandation.pdf#page=8) · [Bulloch et al., genou pédiatrique](https://pubmed.ncbi.nlm.nih.gov/12827123/)

## Biométrie iOS

Une PWA HTTPS peut utiliser WebAuthn. iOS choisit Face ID, Touch ID ou le code de l’appareil pour la vérification locale. L’application peut exiger cette vérification sans choisir le geste. Pour un futur stockage clinique local, la piste étudiée est de chiffrer les données sur l’appareil et de protéger la clé par une passkey compatible avec l’extension PRF, avec une phrase de récupération indépendante pour les appareils incompatibles ou en cas de perte d’accès. La compatibilité et le secours doivent être vérifiés sur iPhone et iPad physiques en mode PWA installée. Cette recette, qui ne conserve pas de dossier, utilise le verrouillage de l’appareil et n’active pas de portail biométrique. [Apple, passkeys sur le web](https://developer.apple.com/documentation/authenticationservices/passkey-use-in-web-browsers) · [Apple, prise en charge PRF](https://developer.apple.com/documentation/safari-release-notes/safari-18-release-notes) · [Passkeys.dev, iOS et iPadOS](https://passkeys.dev/docs/reference/ios/)
