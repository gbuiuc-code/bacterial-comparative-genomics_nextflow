nextflow.enable.dsl=2

params.genomes = 'genomes/*.fasta'
params.cpus = 8

process PROKKA {

   publishDir 'results/prokka', mode: 'copy'
    tag "${genome.simpleName}"

    conda 'bioconda::prokka=1.15.6'

    cpus params.cpus

    input:
    path genome

    output:
    path "*.gff", emit: gff

    script:
    def sample = genome.baseName

    """
    prokka \
        --outdir prokka_${sample} \
        --prefix ${sample} \
        --locustag ${sample} \
        --cpus ${task.cpus} \
        ${genome}

    cp prokka_${sample}/${sample}.gff ${sample}.gff
    """
}

process ROARY {

   publishDir 'results/roary', mode: 'copy'
    tag "Roary"

    conda 'bioconda::roary=3.13.0'

    cpus params.cpus

    input:
    path gff_files

    output:
    path "gene_presence_absence.csv", emit: presence
    path "core_gene_alignment.aln", emit: alignment

    script:
    """
    roary \
        -e \
        -n \
        -v \
        -p ${task.cpus} \
        ${gff_files}
    """
}

process IQTREE {

    publishDir 'results/iqtree', mode: 'copy'
    tag "IQ-TREE 3"

    cpus params.cpus

    input:
    path alignment

    output:
    path "*.treefile"
    path "*.iqtree"
    path "*.log"

    script:
    """
    iqtree3 \
        -s ${alignment} \
        -m MFP \
        -B 1000 \
        -T ${task.cpus}
    """
}

workflow {

    genomes = Channel
        .fromPath(params.genomes, checkIfExists: true)

    gff = PROKKA(genomes)

    roary = ROARY(gff.gff.collect())

    IQTREE(roary.alignment)
}
