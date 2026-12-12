# NADIR 1.4.0 · Édition finale

**200 améliorations et contrôles** regroupés par domaine. Ce décompte détaille les fonctions, les réglages, les corrections techniques et les vérifications ajoutées au jeu. Les points 196 à 200 sont des contrôles automatisés. Les tests de progression maintiennent la santé du joueur et ne mesurent donc pas la difficulté réelle.

**Prise en main** — Tab ouvre la galerie au menu, affiche le plan en partie et change de page dans les paramètres. P ouvre le bilan de carrière. Espace sur les chevrons lance un saut vers les passerelles. F maintenu près d’un allié à terre permet de le relever.

## Connexion à la partie

1. Attendre le premier état de partie reçu avant de lancer une vague.
2. Distinguer la connexion au serveur de la synchronisation du jeu.
3. Afficher un écran d’attente au lieu d’une arène vide.
4. Montrer l’adresse et le port visés pendant la tentative.
5. Indiquer le nombre de secondes restantes.
6. Visualiser le temps écoulé par une barre.
7. Annuler la tentative au clavier avec Échap.
8. Annuler à la souris depuis le panneau de connexion.
9. Revenir au salon après huit secondes sans état de jeu.
10. Ignorer les tentatives doublées pendant une connexion.

## Adresse et erreurs réseau

11. Sélectionner l’adresse précédente à l’ouverture du salon.
12. Remplacer la valeur présélectionnée dès le premier chiffre.
13. Sélectionner tout le champ avec Ctrl+A.
14. Coller une adresse complète avec Ctrl+V.
15. Vider le champ avec Suppr ou Ctrl+Retour arrière.
16. Refuser les adresses IPv4 incomplètes ou hors limites.
17. Distinguer une mauvaise adresse d’un hôte silencieux.
18. Signaler que 127.0.0.1 correspond à la machine locale.
19. Mémoriser l’adresse après une connexion réussie.
20. Effacer le message d’erreur à la reprise de la saisie.

## Cohérence en multijoueur

21. Comparer les versions au premier état reçu par le client.
22. Appliquer la difficulté annoncée par l’hôte à la partie du client.
23. Enregistrer le résultat sous la difficulté jouée.
24. Restaurer le mode réseau préféré du client à la sortie.
25. Conserver la caméra du client entre deux images physiques.
26. Transmettre l’orientation des coéquipiers.
27. Lisser leurs rotations entre deux mises à jour.
28. Prendre en compte les autres joueurs dans le choix de cible des ennemis.
29. Adapter les déplacements de contournement au joueur poursuivi.
30. Écarter les joueurs à terre du choix de cible.

## Présence et interruptions

31. Afficher le nombre de participants sur huit.
32. Montrer les coéquipiers sur le radar.
33. Afficher la santé des autres joueurs près de leur personnage.
34. Donner un retour sonore au client quand il perd de la vie.
35. Remplacer le redémarrage trompeur en pause réseau par l’état du groupe.
36. Maintenir les échanges lorsque l’hôte ouvre le menu de pause.
37. Suspendre la simulation du client pendant cette pause.
38. Signaler la pause de l’hôte et le retard des mises à jour.
39. Quitter une session silencieuse après neuf secondes.
40. Prévenir le joueur en cas de perte de l’hôte.

## Galerie des cartes

41. Présenter les dix cartes dans une grille de deux rangées.
42. Utiliser des vues rendues dans chaque carte comme vignettes.
43. Ouvrir la galerie depuis le nom de carte du menu.
44. Permettre à l’hôte de la consulter dans le salon.
45. Accéder aux chapitres depuis le briefing.
46. Sélectionner une destination au clavier avec les flèches.
47. Accéder directement à une carte avec les touches 1 à 9 et 0.
48. Distinguer le choix au clavier de la vignette survolée.
49. Annuler en retournant à l’écran d’origine.
50. Charger les aperçus uniquement à la première ouverture.

## Progression en histoire

51. Afficher les chapitres verrouillés avec un cadenas.
52. Bloquer la sélection des chapitres encore inaccessibles.
53. Montrer quel chapitre précède chaque chapitre verrouillé.
54. Marquer les chapitres terminés indépendamment du dernier chapitre ouvert.
55. Afficher les fragments déjà acquis sur les vignettes.
56. Compter les fragments dans la galerie et au menu.
57. Montrer les passerelles sur le plan du briefing.
58. Placer les zones de lancement sur ce plan.
59. Indiquer le fragment encore à récupérer dans le briefing.
60. Afficher une conclusion particulière après le dixième chapitre.

## Relief et mobilité

61. Ajouter deux passerelles latérales à chaque terrain.
62. Permettre de circuler sous les passerelles.
63. Varier leur position en fonction des obstacles de chaque carte.
64. Distinguer les deux côtés avec des balises lumineuses de couleurs différentes.
65. Signaler le sens de projection par des chevrons au sol.
66. Déclencher la projection avec la commande de saut habituelle.
67. Ajuster la trajectoire selon la position de départ sur la dalle.
68. Empêcher une esquive de casser le trajet vers la passerelle.
69. Éviter une seconde projection involontaire à la réception.
70. Déporter les drones pour qu’ils puissent remonter au-dessus des passerelles.

## Chasse aux fragments

71. Placer un fragment facultatif par chapitre.
72. Alterner le côté à explorer selon le chapitre.
73. Animer le fragment par rotation et suspension.
74. Repérer le fragment sur le radar avec un losange doré.
75. Afficher un marqueur au-dessus de l’objet dans le monde.
76. Empêcher la collecte depuis le dessous de la passerelle.
77. Attribuer 75 crédits à chacune des neuf premières découvertes.
78. Augmenter la dernière récompense à 250 crédits.
79. Enregistrer immédiatement les découvertes pour empêcher les gains répétés.
80. Afficher la progression et le bonus après la collecte.

## Secours à l’escouade

81. Permettre de relever un équipier à pied avec F.
82. Marquer les alliés à secourir par une croix sur le radar.
83. Choisir l’allié à terre le plus proche.
84. Vérifier que le secours ne traverse pas les obstacles.
85. Afficher le nom du coéquipier à portée.
86. Montrer l’avancement pendant les 1,15 seconde de secours.
87. Interrompre le geste en cas de dégâts ou d’action incompatible.
88. Restituer 60 % des points de vie et relancer le déplacement de l’allié.
89. Renouveler la possibilité de secours à chaque nouvelle zone de l’histoire.
90. Renouveler le secours par groupe de cinq vagues en Survie et en Blitz.

## Plan en cours de partie

91. Consulter le terrain en maintenant Tab sans quitter la partie.
92. Représenter les volumes des abris à leur échelle réelle.
93. Distinguer les surfaces accessibles en hauteur.
94. Afficher les dalles de saut sur le radar et le plan.
95. Orienter la flèche du joueur selon la caméra.
96. Afficher les positions des ennemis et distinguer Némésis par sa taille.
97. Distinguer les alliés valides des alliés à terre.
98. Afficher les membres de la partie réseau.
99. Reporter le chemin praticable jusqu’au pylône.
100. Situer le fragment restant sur le plan tactique.

## Personnages

101. Séparer le mouvement des jambes gauche et droite.
102. Articuler les genoux indépendamment des cuisses.
103. Faire dépendre le cycle de marche de la distance parcourue.
104. Adoucir le passage de la marche à l’arrêt.
105. Incliner le buste en mouvement.
106. Ajouter une rotation des épaules pendant la foulée.
107. Animer la respiration au repos.
108. Décaler les mouvements de tête entre les personnages.
109. Donner une réaction visuelle aux impacts sur les adversaires humains.
110. Immobiliser l’animation de marche des alliés tombés.

## Modèles et déplacements

111. Dessiner des bottes avec un avant-pied distinct.
112. Séparer les protections de cuisse et de genou.
113. Ajouter des détails de ceinture.
114. Renforcer la silhouette du col et du plastron.
115. Donner du relief à la visière et aux côtés du casque.
116. Repositionner les coudes et les mains pour une posture plus naturelle.
117. Adoucir les changements de direction du regard des alliés.
118. Lisser les rotations des adversaires humains.
119. Animer les personnages distants selon leur mouvement interpolé.
120. Traiter les articulations dans le matériau sans multiplier les objets par membre.

## Confort de déplacement

121. Accepter une commande de saut juste avant de toucher le sol.
122. Tolérer un départ de saut jusqu’à 110 ms après le bord.
123. Conserver la distinction entre saut initial et saut aérien après une chute.
124. Ajouter un mouvement de réception proportionnel à la durée du saut.
125. Ramener le joueur sur la plateforme en cas de chute sous le niveau.
126. Désactiver le balancement du regard avec le réglage de caméra.
127. Neutraliser l’inclinaison de caméra dans ce mode.
128. Réduire les changements de champ de vision liés aux mouvements.
129. Supprimer les traînées périphériques d’esquive en mode confortable.
130. Réinitialiser les mouvements résiduels au début d’une nouvelle partie.

## Difficulté et rythme

131. Porter à sept le nombre maximal d’ennemis simultanés en Survie Extrême.
132. Raccourcir de 20 % les intervalles d’apparition en Extrême.
133. Attendre six secondes avant la régénération en Extrême.
134. Réduire cette régénération à trois points par seconde.
135. Ramener la récupération entre vagues à 20 points en Extrême.
136. Ramener la récupération entre zones à 15 points en Extrême.
137. Plafonner la vitesse d’apparition des vagues infinies.
138. Annoncer les vagues intermédiaires qui contiennent Némésis.
139. Supprimer les projectiles restants quand une zone de campagne est sécurisée.
140. Réinitialiser le rechargement quand une partie recommence.

## Lisibilité et commandes

141. Ajouter une seconde page de paramètres accessible avec Tab.
142. Permettre d’inverser l’axe vertical de la souris.
143. Permettre de masquer les conseils en partie.
144. Raccourcir les indications de début de partie et les retirer près du pylône.
145. Proposer quatre couleurs de viseur.
146. Prévisualiser la couleur dans les paramètres.
147. Ajouter un tracé de viseur plus épais.
148. Corriger l’ouverture excessive du viseur des équipements de fin de boutique.
149. Montrer la perte de santé par une jauge retardée.
150. Corriger l’aide de pause pour les touches de sélection 1 à 9.

## Armurerie et modules

151. Mémoriser l’équipement choisi dans la boutique.
152. Restaurer l’équipement sélectionné au prochain lancement.
153. Faire défiler les équipements dans les deux sens à la molette.
154. Changer les pages de boutique à la molette.
155. Boucler de la dernière page à la première.
156. Compter les objets possédés dans chaque onglet.
157. Indiquer le montant manquant lors d’un achat impossible.
158. Confirmer visuellement la sélection d’un objet.
159. Numéroter les apparences à partir de 1.
160. Afficher combien de fois chaque module a été pris.

## Records et carrière

161. Ajouter un écran de carrière accessible avec P.
162. Suivre les victoires et défaites des parties terminées.
163. Cumuler les cibles éliminées en fin de partie.
164. Conserver le meilleur multiplicateur de série.
165. Totaliser les secours effectués.
166. Mémoriser la vague la plus élevée atteinte en Blitz.
167. Suivre la progression des dix chapitres avec des indicateurs de couleur.
168. Enregistrer un meilleur score par carte, mode et difficulté.
169. Séparer les records des variantes réseau.
170. Enregistrer les meilleurs temps des victoires solo.

## Bilan et ambiance sonore

171. Afficher les crédits gagnés pendant la partie.
172. Afficher la meilleure série de la partie.
173. Distinguer un record local à une carte du record global.
174. Marquer les victoires qui améliorent le chronomètre.
175. Employer le terme zone dans les résultats de campagne.
176. Déclencher les bruits de pas selon la distance parcourue au sol.
177. Sonoriser les réceptions après une chute.
178. Donner une signature sonore au saut assisté.
179. Jouer des sons distincts pour les fragments et les secours.
180. Prévenir discrètement quand la santé tombe sous 23 %.

## Sauvegarde et stabilité

181. Sauvegarder les gains à la fin de chaque vague.
182. Sauvegarder également au moment de sécuriser une zone.
183. Écrire le nouveau profil dans un fichier temporaire.
184. Conserver une copie du dernier profil lisible.
185. Relire la copie de secours si le profil principal est illisible.
186. Signaler un échec de sauvegarde à l’écran.
187. Écarter les types de valeurs incompatibles avec les réglages.
188. Ramener les réglages invalides dans leurs plages admises.
189. Vérifier les anciens scores et les emplacements possédés.
190. Refuser un équipement de départ qui n’a pas été débloqué.

## Performance et contrôle qualité

191. Limiter le nombre d’effets simultanés selon la qualité graphique.
192. Limiter les répétitions de sons qui se superposent.
193. Réduire le rendu à 30 images par seconde en arrière-plan.
194. Couper les effets sonores lors d’une perte de focus.
195. Ajouter seize nouveaux libellés dans les 21 langues.
196. Tester l’annulation et l’expiration de la connexion.
197. Tester physiquement les vingt trajectoires de saut assisté.
198. Tester la collecte unique et le bonus du dernier fragment.
199. Vérifier la pause de l’hôte avec plusieurs clients simulés.
200. Étendre le contrôle d’affichage à quinze écrans par langue.
