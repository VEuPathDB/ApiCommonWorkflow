package ApiCommonWorkflow::Main::WorkflowSteps::MakeOrthoFinderReassignmentApplyNextflowConfig;

@ISA = (ApiCommonWorkflow::Main::WorkflowSteps::WorkflowStep);

use strict;
use warnings;
use ApiCommonWorkflow::Main::WorkflowSteps::WorkflowStep;

# Reused by both orthoFinderPeripheral.xml and orthoFinderIncremental.xml, same
# pattern as MakeOrthoFinderReassignmentCentroidNextflowConfig.
sub run {
  my ($self, $test, $undo) = @_;

  my $flaggedProteins = $self->getParamValue("flaggedProteins");
  my $newBestRepsFullFasta = $self->getParamValue("newBestRepsFullFasta");
  my $newCoreBestReps = $self->getParamValue("newCoreBestReps");
  my $centroidsTsv = $self->getParamValue("centroidsTsv");
  my $oldDistanceStats = $self->getParamValue("oldDistanceStats");
  my $newDistanceStats = $self->getParamValue("newDistanceStats");
  my $fullGroupFile = $self->getParamValue("fullGroupFile");
  my $fullProteome = $self->getParamValue("fullProteome");
  my $coreBestReps = $self->getParamValue("coreBestReps");
  my $residualBestReps = $self->getParamValue("residualBestReps");

  my $resultsDirectory = $self->getParamValue("clusterResultDir");
  my $configPath = join("/", $self->getWorkflowDataDir(),  $self->getParamValue("analysisDir"), $self->getParamValue("configFileName"));

  my $workingDirRelativePath = $self->getParamValue("workingDirRelativePath");

  my $flaggedProteinsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $flaggedProteins);
  my $newBestRepsFullFastaInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $newBestRepsFullFasta);
  my $newCoreBestRepsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $newCoreBestReps);
  my $centroidsTsvInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $centroidsTsv);
  my $oldDistanceStatsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $oldDistanceStats);
  my $newDistanceStatsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $newDistanceStats);
  my $fullGroupFileInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $fullGroupFile);
  my $fullProteomeInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $fullProteome);
  my $coreBestRepsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $coreBestReps);
  my $residualBestRepsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $residualBestReps);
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
    entry = \"reassignmentApplyEntry\"
    outputDir = \"$resultsDirectoryInNextflowWorkingDirOnCluster\"
    flaggedProteins = \"$flaggedProteinsInNextflowWorkingDirOnCluster\"
    newBestRepsFullFasta = \"$newBestRepsFullFastaInNextflowWorkingDirOnCluster\"
    newCoreBestReps = \"$newCoreBestRepsInNextflowWorkingDirOnCluster\"
    centroidsTsv = \"$centroidsTsvInNextflowWorkingDirOnCluster\"
    oldDistanceStats = \"$oldDistanceStatsInNextflowWorkingDirOnCluster\"
    newDistanceStats = \"$newDistanceStatsInNextflowWorkingDirOnCluster\"
    fullGroupFile = \"$fullGroupFileInNextflowWorkingDirOnCluster\"
    fullProteome = \"$fullProteomeInNextflowWorkingDirOnCluster\"
    coreBestReps = \"$coreBestRepsInNextflowWorkingDirOnCluster\"
    residualBestReps = \"$residualBestRepsInNextflowWorkingDirOnCluster\"
    exactCentroidLimit = 2000
    centroidDiamondArgs = \'--very-sensitive -e 1e-3\'
    distanceDiamondOutputFields = \"qseqid sseqid evalue\"
    globalSearchEvalue = 1
    exponentImprovement = 2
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
