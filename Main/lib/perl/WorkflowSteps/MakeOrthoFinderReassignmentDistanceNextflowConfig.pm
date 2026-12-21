package ApiCommonWorkflow::Main::WorkflowSteps::MakeOrthoFinderReassignmentDistanceNextflowConfig;

@ISA = (ApiCommonWorkflow::Main::WorkflowSteps::WorkflowStep);

use strict;
use warnings;
use ApiCommonWorkflow::Main::WorkflowSteps::WorkflowStep;

# Reused by both orthoFinderPeripheral.xml and orthoFinderIncremental.xml, same
# pattern as MakeOrthoFinderReassignmentCentroidNextflowConfig. residualGroupFastasDir
# and touchedGroups are both optional -- pass empty string paramValues (not omitted;
# getParamValue requires the paramValue to be present even if blank) on the full-rebuild
# call site, real paths on the incremental call site (see main.nf's
# reassignmentDistanceEntry for how an empty params.residualGroupFastasDir/
# params.touchedGroups is handled on the Nextflow side).
sub run {
  my ($self, $test, $undo) = @_;

  my $coreGroupFastasDir = $self->getParamValue("coreGroupFastasDir");
  my $residualGroupFastasDir = $self->getParamValue("residualGroupFastasDir");
  my $newCoreBestReps = $self->getParamValue("newCoreBestReps");
  my $residualBestReps = $self->getParamValue("residualBestReps");
  my $fullGroupFile = $self->getParamValue("fullGroupFile");
  my $fullProteome = $self->getParamValue("fullProteome");
  my $peripheralFasta = $self->getParamValue("peripheralFasta");
  my $residualFasta = $self->getParamValue("residualFasta");
  my $intraGroupBlastFile = $self->getParamValue("intraGroupBlastFile");
  my $intraResidualGroupBlastFile = $self->getParamValue("intraResidualGroupBlastFile");
  my $touchedGroups = $self->getParamValue("touchedGroups");

  my $resultsDirectory = $self->getParamValue("clusterResultDir");
  my $configPath = join("/", $self->getWorkflowDataDir(),  $self->getParamValue("analysisDir"), $self->getParamValue("configFileName"));

  my $workingDirRelativePath = $self->getParamValue("workingDirRelativePath");

  my $coreGroupFastasDirInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $coreGroupFastasDir);
  my $newCoreBestRepsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $newCoreBestReps);
  my $residualBestRepsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $residualBestReps);
  my $fullGroupFileInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $fullGroupFile);
  my $fullProteomeInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $fullProteome);
  my $peripheralFastaInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $peripheralFasta);
  my $residualFastaInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $residualFasta);
  my $intraGroupBlastFileInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $intraGroupBlastFile);
  my $intraResidualGroupBlastFileInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $intraResidualGroupBlastFile);
  my $resultsDirectoryInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $resultsDirectory);

  # Optional: only resolve to a cluster path (and only emit a params line for it,
  # below) when actually provided.
  my $residualGroupFastasDirInNextflowWorkingDirOnCluster = $residualGroupFastasDir
    ? $self->relativePathToNextflowClusterPath($workingDirRelativePath, $residualGroupFastasDir)
    : "";
  my $touchedGroupsInNextflowWorkingDirOnCluster = $touchedGroups
    ? $self->relativePathToNextflowClusterPath($workingDirRelativePath, $touchedGroups)
    : "";

  my $residualGroupFastasDirParamLine = $residualGroupFastasDir
    ? "    residualGroupFastasDir = \"$residualGroupFastasDirInNextflowWorkingDirOnCluster\"\n" : "";
  my $touchedGroupsParamLine = $touchedGroups
    ? "    touchedGroups = \"$touchedGroupsInNextflowWorkingDirOnCluster\"\n" : "";

  my $executor = $self->getClusterExecutor();
  my $lsfScratch = ($executor eq 'lsf') ? "\n  NXF_SCRATCH = '\${LSF_TMPDIR:-}'" : '';
  my $queue = $self->getClusterQueue();

  if ($undo) {
    $self->runCmd(0,"rm -rf $configPath");
  } else {
    open(F, ">", $configPath) or die "$! :Can't open config file '$configPath' for writing";

    print F
"
params {
    entry = \"reassignmentDistanceEntry\"
    outputDir = \"$resultsDirectoryInNextflowWorkingDirOnCluster\"
    coreGroupFastasDir = \"$coreGroupFastasDirInNextflowWorkingDirOnCluster\"
${residualGroupFastasDirParamLine}    newCoreBestReps = \"$newCoreBestRepsInNextflowWorkingDirOnCluster\"
    residualBestReps = \"$residualBestRepsInNextflowWorkingDirOnCluster\"
    fullGroupFile = \"$fullGroupFileInNextflowWorkingDirOnCluster\"
    fullProteome = \"$fullProteomeInNextflowWorkingDirOnCluster\"
    peripheralFasta = \"$peripheralFastaInNextflowWorkingDirOnCluster\"
    residualFasta = \"$residualFastaInNextflowWorkingDirOnCluster\"
    intraGroupBlastFile = \"$intraGroupBlastFileInNextflowWorkingDirOnCluster\"
    intraResidualGroupBlastFile = \"$intraResidualGroupBlastFileInNextflowWorkingDirOnCluster\"
${touchedGroupsParamLine}    distanceBatchSize = 2000
    distanceEvalue = 1
    distanceThreshold = \"1e-15\"
    distanceDiamondOutputFields = \"qseqid sseqid evalue\"
}

process {
  beforeScript = 'module load apptainer/1.4.1 && unset LD_LIBRARY_PATH'
  executor = \'$executor\'
  queue = \'$queue\'
}

env {
  _JAVA_OPTIONS=\"-Xmx8192M\"
  NXF_OPTS=\"-Xmx8192M\"
  NXF_JVM_ARGS=\"-Xmx8192M\"$lsfScratch
}

singularity {
  enabled = true
  autoMounts = true
}
";
  close(F);
 }
}

1;
