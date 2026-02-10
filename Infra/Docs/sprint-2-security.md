# Sprint 2 – Sécurité Réseau (AWS)

## Objectif
Mettre en place une sécurité réseau **type entreprise** basée sur le 
principe du **moindre privilège**, avec des contrôles à plusieurs niveaux 
(Security Groups + NACL).

---

## Schéma d’architecture (simplifié)

Internet  
↓  
[ ALB – Subnet Public ]  
↓  
[ APP – Subnets Privés APP ]  
↓  
[ DB – Subnets Privés DB ]

(Segmentation réseau + contrôles des flux)

---

## Flux AUTORISÉS
1. Internet → ALB (HTTPS 443)
2. Internet → ALB (HTTP 80 – redirection)
3. ALB → APP (port applicatif interne)
4. APP → DB (PostgreSQL 5432)
5. APP → Internet (sortant via NAT)
6. APP → AWS S3 (via VPC Endpoint)
7. Réponses réseau via ports éphémères (1024–65535)
8. Logs réseau → CloudWatch (VPC Flow Logs)
9. Communication intra-AZ et inter-AZ
10. Accès AWS interne via endpoints (sans Internet)

---

## Flux INTERDITS
1. Internet → APP (bloqué)
2. Internet → DB (bloqué)
3. ALB → DB (bloqué)
4. APP → APP direct non nécessaire
5. DB → Internet (aucune sortie)
6. Accès public aux subnets privés
7. Accès DB depuis autre que APP
8. Trafic non explicitement autorisé (deny par défaut)
9. Accès réseau hors VPC
10. Bypass des Security Groups par design

---

## Contrôles de sécurité mis en place

### Security Groups (stateful)
- SG ALB : entrée Internet contrôlée
- SG APP : accepte uniquement le trafic depuis ALB
- SG DB : accepte uniquement le trafic depuis APP

### Network ACL (stateless)
- NACL Public : HTTP/HTTPS + retours
- NACL APP : flux contrôlés ALB ↔ APP ↔ DB
- NACL DB : accès strict depuis APP uniquement

### Observabilité
- VPC Flow Logs activés (traffic_type = ALL)
- Logs envoyés vers CloudWatch
- Analyse possible des flux autorisés et rejetés

---
## Schéma d’architecture – Réseau & Sécurité
![Schéma réseau Sprint 2](images/SPRINT02_NETWORKING.png)

## Preuves (captures AWS Console)
### Security Groups
## Preuves – Security Groups
![SG ALB](images/SG_ALB.png)
![SG APP](images/SG_APP.png)
![SG DB](images/SG_DB.png)

## Preuves – Network ACL
![NACL 01](images/NACL.png)
![NACL 02](images/NACL_02.png)
![NACL 03](images/NACL_03.png)
![NACL 04](images/NACL_04.png)

## Preuves – VPC Flow Logs
![Flow Logs 01](images/FLOW_LOGS.png)
![Flow Logs 02](images/FLOW_LOGS02.png)

---
## Conclusion
Cette architecture applique une **défense en profondeur** :
- Segmentation réseau
- Moindre privilège
- Isolation des données sensibles
- Audit et traçabilité réseau

Elle correspond aux **exigences sécurité des environnements cloud 
professionnels**, notamment pour des données sensibles (ex: médical / 
RGPD).

