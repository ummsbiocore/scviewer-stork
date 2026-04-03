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
 path "${name}_scViewer.rds"  ,emit:g_0_rdsFile00 

script:
"""

cp ${rdsfile} ${name}_scViewer.rds

"""
}


workflow {


scViewer_Stork(g_1_0_g_0)
g_0_rdsFile00 = scViewer_Stork.out.g_0_rdsFile00


}

workflow.onComplete {
println "##Pipeline execution summary##"
println "---------------------------"
println "##Completed at: $workflow.complete"
println "##Duration: ${workflow.duration}"
println "##Success: ${workflow.success ? 'OK' : 'failed' }"
println "##Exit status: ${workflow.exitStatus}"
}
