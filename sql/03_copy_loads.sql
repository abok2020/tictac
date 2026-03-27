\copy staging.disease_target_association_raw FROM 'disease_target_association_with_doid.tsv' WITH (FORMAT csv, HEADER true, DELIMITER E'\t');
\copy staging.ranking_info_raw FROM 'ranking_info.tsv' WITH (FORMAT csv, HEADER true, DELIMITER E'\t');
\copy staging.study_refs_raw FROM 'aact_study_refs.tsv' WITH (FORMAT csv, HEADER true, DELIMITER E'\t');
\copy staging.study_refs_trans_raw FROM 'aact_study_refs_trans_corrected.tsv' WITH (FORMAT csv, HEADER true, DELIMITER E'\t');
\copy staging.sddt_links_raw FROM 'sddt_links.tsv' WITH (FORMAT csv, HEADER true, DELIMITER E'\t');
\copy staging.tcrd_targets_raw FROM 'tcrd_targets.tsv' WITH (FORMAT csv, HEADER true, DELIMITER E'\t');
