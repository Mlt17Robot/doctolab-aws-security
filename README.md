# Secure AWS Network Architecture – Medical Platform (Terraform)

## Contexte
Ce projet simule l’infrastructure réseau et sécurité d’une **plateforme médicale** (prise 
de rendez-vous, données patients),
dans un contexte de **données sensibles (RGPD)** et de **fortes exigences de sécurité**.

L’objectif est de concevoir une architecture **réaliste, sécurisée et hautement 
disponible**, proche des attentes du monde professionnel.

---

## Objectifs du projet
- Concevoir un réseau AWS **sécurisé et segmenté**
- Appliquer le **principe du moindre privilège**
- Empêcher toute exposition directe des données sensibles
- Mettre en place une **défense en profondeur**
- Documenter chaque choix comme en entreprise
- Déployer l’infrastructure via **Terraform (Infrastructure as Code)**

---

## Architecture globale

### Vue réseau & sécurité (Sprint 1 & 2)
![Architecture réseau et sécurité](Infra/Docs/images/SPRINT02_NETWORKING.png)

**Principes appliqués :**
- Principe du moindre privilège  
- Aucun accès public à la base de données  
- Contrôles stateful (Security Groups) et stateless (NACL)  
- Audit et traçabilité réseau activés (VPC Flow Logs)

---

## Description de l’architecture

### Réseau
- VPC dédié (`10.10.0.0/16`)
- 2 Availability Zones (haute disponibilité)
- Subnets :
  - Public (ALB, NAT Gateway)
  - Private App (serveurs applicatifs)
  - Private DB (Amazon RDS)

### Accès Internet
- Internet Gateway pour les subnets publics
- NAT Gateway (1 par AZ) pour la sortie Internet des subnets privés
- Aucun accès entrant depuis Internet vers les subnets privés

---

## Sécurité (Sprint 2)

### Security Groups (stateful)
- **ALB** : accepte HTTPS depuis Internet
- **Application** : accepte uniquement le trafic depuis l’ALB
- **Base de données** : accepte uniquement le trafic depuis l’application

### Network ACL (stateless)
- NACL Public : HTTP/HTTPS autorisés
- NACL App : flux strictement contrôlés
- NACL DB : accès limité aux subnets App uniquement

### Observabilité
- **VPC Flow Logs activés**
- Logs envoyés vers **CloudWatch**
- Analyse possible des flux autorisés et bloqués

---

## Infrastructure as Code
- Terraform (structure modulaire)
- Séparation environnements / modules
- Variables et outputs clairs
- Code lisible et maintenable

---

## Structure du projet

└── Infra
    ├── Docs
    │   ├── images
    │   │   ├── FLOW_LOGS.png
    │   │   ├── FLOW_LOGS02.png
    │   │   ├── NACL.png
    │   │   ├── NACL_02.png
    │   │   ├── NACL_03.png
    │   │   ├── NACL_04.png
    │   │   ├── SG_ALB.png
    │   │   ├── SG_APP.png
    │   │   ├── SG_DB.png
    │   │   └── SPRINT02_NETWORKING.png
    │   └── sprint-2-security.md
    ├── README.md
    └── terraform
        ├── envs
        │   └── dev
        │       ├── main.tf
        │       ├── outputs.tf
        │       ├── providers.tf
        │       ├── terraform.tfvars
        │       ├── variables.tf
        │       └── versions.tf
        └── modules
            └── network
                ├── main.tf
                ├── outputs.tf
                └── variables.tf


---

## Ce que démontre ce projet
- Conception réseau AWS niveau entreprise
- Compréhension des flux et de la sécurité cloud
- Maîtrise des bonnes pratiques Terraform
- Capacité à documenter et expliquer ses choix
- Approche orientée **Cloud Security**

---

## Prochaines étapes
- Sprint 3 : Application Load Balancer + HTTPS (ACM)
- Sprint 4 : RDS PostgreSQL Multi-AZ
- Sprint 5 : IAM avancé, Secrets Manager, WAF
- Sprint 6 : Monitoring & détection (GuardDuty, Security Hub, Macie)

---

## Auteur
Projet réalisé dans une démarche de montée en compétences en **Cloud & AWS Security**.

