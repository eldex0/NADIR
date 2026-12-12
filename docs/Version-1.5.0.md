# NADIR · 1.5.0

[Télécharger la version Windows](https://github.com/eldex0/NADIR/releases/tag/v1.5.0)

- Les alliés vérifient la visibilité jusqu’au centre de la cible. Le test `tests/mission.gd` compare le même drone visible puis masqué par un mur, contrôle les crédits et vérifie les objectifs et la surchauffe.
- En coop, chaque joueur démarre sur une cellule libre. Les invités transmettent leur temps d’esquive. Les contacts et le bonus de vague ont des règles communes. Un joueur à terre suit un partenaire actif et revient avec 60 PV à la vague suivante. La défaite survient quand toute l’équipe est à terre. Le départ de l’hôte ferme toujours la session.
- La campagne comporte 8 zones classiques, 8 captures, 6 sprints facultatifs, 6 doubles relais et une extraction finale. Le parcours de test couvre 29 zones et 36 étapes. La reprise reste par chapitre.
- En Extrême, Survie et Blitz pénalisent l’immobilité pendant les combats. Déplace-toi de 2,5 m pour annuler la surchauffe. Une victoire en Survie donne 300 crédits supplémentaires. Le délai minimal d’Impulsion est de 0,32 s.
- Les contrôles ont couvert 315 écrans, 21 langues, les profils temporaires, les passerelles, les fragments, les secours, la campagne, les modules Blitz et trois instances ENet sur le même PC dans les dix modes. Les tests de parcours restaurent les PV. Un essai complémentaire sans cette aide, en Extrême sur Signal avec visée automatisée et Surcharge, a atteint la victoire en mouvement et échoué à la vague 5 sans mouvement.
- Le portable Windows a terminé les scénarios automatisés sur Archives et sur Signal en Extrême. Le CRC et les quatre fichiers intégrés de l’installeur ont été comparés. Les exécutables sont non signés. L’installation réelle, le réseau entre deux PC et l’équilibrage sur des parties humaines restent à vérifier.
- Deux mesures avec le portable sur Archives en 1080p Ultra sans plafond ont donné 191,9 et 171,2 i/s. La seconde suivait un essai 1.4.0 à 166,4 i/s. Les 95es centiles étaient respectivement de 9,61 et 9,89 ms pour la 1.5.0. Les sessions durent 11 secondes et ne garantissent pas 144 i/s constants.
