package ApiCommonWorkflow::Main::WorkflowSteps::MakeOrthoFinderReassignmentCentroidNextflowConfig;

@ISA = (ApiCommonWorkflow::Main::WorkflowSteps::WorkflowStep);

use strict;
use warnings;
use ApiCommonWorkflow::Main::WorkflowSteps::WorkflowStep;

# Reused by both orthoFinderPeripheral.xml (coreGroupFastasDir/coreBestReps pointed at
# peripheralEntryResults -- every core/peripheral group) and orthoFinderIncremental.xml
# (pointed at incrementalTouchedGroupsEntryResults/touchedGroupFastas and
# mergedCoreBestReps.txt -- touched groups only), same reuse pattern as
# MakeOrthoFinderPostProcessingEntryNextflowConfig across both XML files.
sub run {
  my ($self, $test, $undo) = @_;

  my $coreGroupFastasDir = $self->getParamValue("coreGroupFastasDir");
  my $coreBestReps = $self->getParamValue("coreBestReps");

  my $resultsDirectory = $self->getParamValue("clusterResultDir");
  my $configPath = join("/", $self->getWorkflowDataDir(),  $self->getParamValue("analysisDir"), $self->getParamValue("configFileName"));

  my $workingDirRelativePath = $self->getParamValue("workingDirRelativePath");

  my $coreGroupFastasDirInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $coreGroupFastasDir);
  my $coreBestRepsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $coreBestReps);
  my $resultsDirectoryInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $resultsDirectory);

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
    entry = \"reassignmentCentroidEntry\"
    outputDir = \"$resultsDirectoryInNextflowWorkingDirOnCluster\"
    coreGroupFastasDir = \"$coreGroupFastasDirInNextflowWorkingDirOnCluster\"
    coreBestReps = \"$coreBestRepsInNextflowWorkingDirOnCluster\"
    exactCentroidLimit = 2000
    centroidDiamondArgs = \'--very-sensitive -e 1e-3\'
    classifyBatchSize = 5000
    exactBatchSize = 200
    largeBatchSize = 20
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
