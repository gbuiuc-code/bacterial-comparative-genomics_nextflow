This repository presents a complete Nextflow pipeline for bacterial comparative genomics. The workflow integrates three major bioinformatics tools: Prokka, Roary, and IQ-TREE 3.

The pipeline begins with bacterial genome FASTA files and performs genome annotation using Prokka, followed by pangenome analysis using Roary. The resulting core-gene alignment is then used by IQ-TREE 3 to construct a maximum-likelihood phylogenetic tree.
