library(Battenberg);
library(optparse);

option.list <- list(
    make_option(c('-t', '--tumourname'), type = 'character', help = 'Tumour name or ordered names such as c(T1,T2)'),
    make_option(c('-n', '--normalname'), type = 'character', help = 'Shared matched normal sample name'),
    make_option('--tb', type = 'character', help = 'Tumour BAM or BAMs in the same order as -t, e.g. c(T1.bam,T2.bam)'),
    make_option('--nb', type = 'character', help = 'Shared matched normal BAM file'),
    make_option('--sex', type = 'character', help = 'Sample sex (male or female)'),
    make_option(c('-o', '--output'), type = 'character', help = 'Existing output directory'),
    make_option(c('-g', '--ref_genome_build'), type = 'character', default = 'GRCh38', help = 'GRCh37/hg19 or GRCh38/hg38 (default %default)'),
    make_option('--skip_allelecount', type = 'logical', action = 'store_true', default = FALSE, help = 'Reuse existing allele counts'),
    make_option('--skip_preprocessing', type = 'logical', action = 'store_true', default = FALSE, help = 'Reuse preprocessed data'),
    make_option('--skip_phasing', type = 'logical', action = 'store_true', default = FALSE, help = 'Reuse phased data'),
    make_option('--cpu', type = 'numeric', default = 8, help = 'Number of threads (default %default)'),
    make_option('--bp', type = 'character', help = 'Prior breakpoints file with chromosome and position columns'),
    make_option('--min_ploidy', type = 'double', default = 1.6, help = 'Minimum ploidy (default %default)'),
    make_option('--max_ploidy', type = 'double', default = 4.8, help = 'Maximum ploidy (default %default)'),
    make_option('--min_rho', type = 'double', default = 0.1, help = 'Minimum tumour purity (default %default)'),
    make_option('--max_rho', type = 'double', default = 1.0, help = 'Maximum tumour purity (default %default)'),
    make_option('--platform_gamma', type = 'numeric', default = 1, help = 'Platform scaling factor (default %default)'),
    make_option('--phasing_gamma', type = 'numeric', default = 1, help = 'Phasing penalty (default %default)'),
    make_option('--segmentation_gamma', type = 'numeric', default = 10, help = 'Segmentation penalty (default %default)'),
    make_option('--segmentation_kmin', type = 'numeric', default = 3, help = 'Minimum probes per segment (default %default)'),
    make_option('--phasing_kmin', type = 'numeric', default = 1, help = 'Minimum probes for phasing (default %default)'),
    make_option('--clonality_dist_metric', type = 'numeric', default = 0, help = 'Clonality distance metric (default %default)'),
    make_option('--ascat_dist_metric', type = 'numeric', default = 1, help = 'ASCAT distance metric (default %default)'),
    make_option('--min_goodness_of_fit', type = 'double', default = 0.63, help = 'Minimum goodness of fit (default %default)'),
    make_option('--balanced_threshold', type = 'double', default = 0.51, help = 'Uninformative BAF threshold (default %default)'),
    make_option('--min_normal_depth', type = 'numeric', default = 10, help = 'Minimum normal read depth (default %default)'),
    make_option('--min_base_qual', type = 'numeric', default = 20, help = 'Minimum base quality (default %default)'),
    make_option('--min_map_qual', type = 'numeric', default = 35, help = 'Minimum mapping quality (default %default)'),
    make_option('--calc_seg_baf_option', type = 'numeric', default = 3, help = 'BAF summary method per segment (default %default)'),
    make_option('--data_type', type = 'character', default = 'wgs', help = 'Input data type (default %default)')
    );

opt <- parse_args(OptionParser(option_list = option.list));

# Parse the upstream c(...) syntax as text, preserving the order of the samples.
parse.samples <- function(value, flag) {
    if (is.null(value)) {
        return(NULL);
        }
    value <- trimws(value);
    if (startsWith(value, 'c(')) {
        if (!endsWith(value, ')') || endsWith(value, ',)')) {
            stop('Invalid list for ', flag, '. Use c(value1,value2).');
            }
        entries <- substr(value, 3, nchar(value) - 1);
        value <- trimws(strsplit(entries, ',', fixed = TRUE)[[1]]);
        }
    if (length(value) == 0 || any(!nzchar(value))) {
        stop('Empty entry in ', flag, '.');
        }
    return(value);
    }

if (is.null(opt$tumourname) || is.null(opt$normalname) || is.null(opt$output)) {
    stop('Provide -t, -n and -o for paired analysis.');
    }
if (is.null(opt$sex) || !tolower(opt$sex) %in% c('male', 'female')) {
    stop('Provide --sex male or --sex female.');
    }

opt$tumourname <- parse.samples(opt$tumourname, '-t');
opt$tb <- parse.samples(opt$tb, '--tb');
opt$normalname <- parse.samples(opt$normalname, '-n');
opt$nb <- parse.samples(opt$nb, '--nb');
if (length(opt$normalname) != 1 || length(opt$nb) > 1) {
    stop('Provide one shared matched normal for all tumours.');
    }
if (anyDuplicated(c(opt$tumourname, opt$normalname)) > 0) {
    stop('Use distinct names for each tumour and the matched normal.');
    }
if (!is.null(opt$tb) && length(opt$tb) != length(opt$tumourname)) {
    stop('Provide one BAM in --tb for each tumour in -t, in the same order.');
    }
if (length(opt$tumourname) > 1 && tolower(opt$data_type) != 'wgs') {
    stop('Multi-tumour analysis requires WGS data.');
    }

count.alleles <- !opt$skip_preprocessing && !opt$skip_allelecount;
if (count.alleles) {
    if (is.null(opt$tb) || is.null(opt$nb)) {
        stop('Provide --tb and --nb for allele counting.');
        }
    opt$tb <- normalizePath(opt$tb, mustWork = TRUE);
    opt$nb <- normalizePath(opt$nb, mustWork = TRUE);
    }
if (!is.null(opt$bp)) {
    opt$bp <- normalizePath(opt$bp, mustWork = TRUE);
    }

builds <- c(GRCh37 = 'hg19', GRCh38 = 'hg38', hg19 = 'hg19', hg38 = 'hg38');
genome.build <- unname(builds[opt$ref_genome_build]);
if (is.na(genome.build)) {
    stop('Use GRCh37/hg19 or GRCh38/hg38 for --ref_genome_build.');
    }

reference.dir <- '/opt/battenberg_reference';
if (genome.build == 'hg38' && dir.exists(file.path(reference.dir, '1000G_loci_hg38'))) {
    prefix <- '1000G_loci_hg38/1kg.phase3.v5a_GRCh38nounref_';
    loci <- paste0(prefix, 'loci_chr');
    alleles <- paste0(prefix, 'allele_index_chr');
    gc.prefix <- 'GC_correction_hg38/1000G_GC_chr';
    replication.prefix <- 'RT_correction_hg38/1000G_RT_chr';
    problem.loci <- 'probloci/probloci.hg38_22072022.txt.gz';
    if (!file.exists(file.path(reference.dir, problem.loci))) {
        problem.loci <- 'probloci/probloci.txt.gz';
        }

    # The v3 bundle includes both contig styles. Older lab bundles contain just one.
    chr.loci <- paste0(prefix, 'loci_chrstring_chr');
    if (tolower(opt$data_type) == 'wgs' && count.alleles &&
        file.exists(file.path(reference.dir, paste0(chr.loci, '1.txt')))) {
        has.chr <- vapply(c(opt$tb, opt$nb), function(bam) {
            targets <- Rsamtools::scanBamHeader(bam)[[1]]$targets;
            'chr1' %in% names(targets);
            }, logical(1));
        if (any(has.chr) && !all(has.chr)) {
            stop('All tumour and normal BAMs must use the same chromosome naming convention.');
            }
        if (all(has.chr)) {
            loci <- chr.loci;
            }
        }
    } else if (genome.build == 'hg19' && dir.exists(file.path(reference.dir, 'battenberg_1000genomesloci2012_v3'))) {
    loci <- 'battenberg_1000genomesloci2012_v3/1000genomesloci2012_chr';
    alleles <- 'battenberg_1000genomesloci2012_v3/1000genomesAlleles2012_chr';
    gc.prefix <- 'battenberg_wgs_gc_correction_1000g_v3/1000_genomes_GC_corr_chr_';
    replication.prefix <- 'battenberg_wgs_replic_correction_1000g_v3/1000_genomes_replication_timing_chr_';
    problem.loci <- 'probloci.hg19.noMHCregion_10082022.txt.gz';
    if (!file.exists(file.path(reference.dir, problem.loci))) {
        problem.loci <- 'probloci_270415.txt.gz';
        }
    } else {
    # Standardized Boutros Lab layout for either genome build.
    loci <- '1000_genomes_loci/1000_genomes_loci_chr';
    alleles <- '1000_genomes_loci/1000_genomes_allele_index_chr';
    gc.prefix <- '1000_genomes_gcContent/1000_genomes_GC_corr_chr';
    replication.prefix <- 'battenberg_wgs_replication_timing_correction_1000_genomes/1000_genomes_replication_timing_chr';
    problem.loci <- 'battenberg_problem_loci/probloci.txt.gz';
    }

setwd(opt$output);
options(bitmapType = 'cairo');

# In v3, g1000prefix supplies the loci to alleleCounter and g1000allelesprefix supplies the allele index.
battenberg(
    analysis = 'paired',
    samplename = opt$tumourname,
    normalname = opt$normalname,
    sample_data_file = opt$tb,
    normal_data_file = opt$nb,
    ismale = tolower(opt$sex) == 'male',
    genomebuild = genome.build,
    imputeinfofile = file.path(reference.dir, 'impute_info.txt'),
    g1000prefix = file.path(reference.dir, loci),
    g1000allelesprefix = file.path(reference.dir, alleles),
    gccorrectprefix = file.path(reference.dir, gc.prefix),
    repliccorrectprefix = file.path(reference.dir, replication.prefix),
    problemloci = file.path(reference.dir, problem.loci),
    data_type = opt$data_type,
    usebeagle = FALSE,
    impute_exe = 'impute2',
    allelecounter_exe = 'alleleCounter',
    nthreads = opt$cpu,
    platform_gamma = opt$platform_gamma,
    phasing_gamma = opt$phasing_gamma,
    segmentation_gamma = opt$segmentation_gamma,
    segmentation_kmin = opt$segmentation_kmin,
    phasing_kmin = opt$phasing_kmin,
    clonality_dist_metric = opt$clonality_dist_metric,
    ascat_dist_metric = opt$ascat_dist_metric,
    min_ploidy = opt$min_ploidy,
    max_ploidy = opt$max_ploidy,
    min_rho = opt$min_rho,
    max_rho = opt$max_rho,
    min_goodness = opt$min_goodness_of_fit,
    uninformative_BAF_threshold = opt$balanced_threshold,
    min_normal_depth = opt$min_normal_depth,
    min_base_qual = opt$min_base_qual,
    min_map_qual = opt$min_map_qual,
    calc_seg_baf_option = opt$calc_seg_baf_option,
    skip_allele_counting = opt$skip_allelecount,
    skip_preprocessing = opt$skip_preprocessing,
    skip_phasing = opt$skip_phasing,
    prior_breakpoints_file = opt$bp
    );
