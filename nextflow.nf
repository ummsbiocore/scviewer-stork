$HOSTNAME = ""
params.outdir = 'results'  


if (!params.RDSInput){params.RDSInput = ""} 

if (params.RDSInput){
   Channel.fromPath(params.RDSInput, type: 'any').map{ file -> tuple(file.baseName, file) }.set{g_1_0_g_0}
} else {
	g_1_0_g_0 = Channel.empty()
}


process scViewer_Stork {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /${name}_scViewer.rds$/) "RDS_Output/$filename"}
input:
 tuple val(name), file(rdsfile)

output:
 path "${name}_scViewer.rds"  ,emit:g_0_rdsFile00_g_3 

script:
"""

cp ${rdsfile} ${name}_scViewer.rds

"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 60
}
//* platform
//* platform
//* autofill

process Create_h5ad {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.h5ad$/) "H5AD_Output/$filename"}
input:
 path seurat_obj

output:
 path "*.h5ad"  ,emit:g_3_h5_file00 

label 'scrna_seurat'

script:
"""
#!/usr/bin/env Rscript

# libraries
library(Seurat)
library(SeuratDisk)

# read data
seurat_obj <- readRDS("${seurat_obj}")

for (var in colnames(seurat_obj@meta.data)) {
  if (is.factor(seurat_obj@meta.data[,var])) {
    seurat_obj@meta.data[,var]=as.character(seurat_obj@meta.data[,var])
  }
}

# save h5ad file
seu_name <- gsub(".rds","","${seurat_obj}")
SaveH5Seurat(seurat_obj, filename = paste0(seu_name,".h5Seurat"))
Convert(paste0(seu_name,".h5Seurat"), dest = "h5ad")
"""


}


workflow {


scViewer_Stork(g_1_0_g_0)
g_0_rdsFile00_g_3 = scViewer_Stork.out.g_0_rdsFile00_g_3


Create_h5ad(g_0_rdsFile00_g_3)
g_3_h5_file00 = Create_h5ad.out.g_3_h5_file00


}

workflow.onComplete {
println "##Pipeline execution summary##"
println "---------------------------"
println "##Completed at: $workflow.complete"
println "##Duration: ${workflow.duration}"
println "##Success: ${workflow.success ? 'OK' : 'failed' }"
println "##Exit status: ${workflow.exitStatus}"
}
