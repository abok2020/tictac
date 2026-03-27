# TICTAC Architecture Diagram

## Conceptual Layers

TICTAC is organized into three layers:

1. Canonical entities (stable identifiers)
2. Evidence & provenance (explicit relationships)
3. Exploration & performance (views and materialized views)

---

## Entity–Evidence Diagram

```mermaid
graph LR

Disease["Disease (DOID)"]
Target["Target (UniProt)"]
Drug["Drug (ChEMBL / CID)"]
Study["Study (NCT ID)"]
Publication["Publication (PMID)"]

Disease --> DiseaseTarget["Disease_Target"]
Target --> DiseaseTarget

DiseaseTarget --> Evidence["Disease_Target_Study_Drug"]
Study --> Evidence
Drug --> Evidence

Study --> StudyPub["Study_Publication"]
Publication --> StudyPub

Evidence --> MV["mv_tictac_associations"]
DiseaseTarget --> Summary["mv_disease_target_summary_plus"]
