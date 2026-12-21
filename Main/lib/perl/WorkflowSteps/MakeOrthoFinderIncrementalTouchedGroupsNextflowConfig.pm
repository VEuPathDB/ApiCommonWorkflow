package ApiCommonWorkflow::Main::WorkflowSteps::MakeOrthoFinderIncrementalTouchedGroupsNextflowConfig;

@ISA = (ApiCommonWorkflow::Main::WorkflowSteps::WorkflowStep);

use strict;
use warnings;
use ApiCommonWorkflow::Main::WorkflowSteps::WorkflowStep;

sub run {
  my ($self, $test, $undo) = @_;

  my $clusterWorkflowDataDir = $self->getClusterWorkflowDataDir();
  my $updatedStableGroups = $self->getParamValue("updatedStableGroups");
  my $droppedMemberGroups = $self->getParamValue("droppedMemberGroups");
  my $groupAssignments = $self->getParamValue("groupAssignments");
  my $changedOrNewProteomesFasta = $self->getParamValue("changedOrNewProteomesFasta");
  my $fullProteome = $self->getParamValue("fullProteome");
  my $previousFullProteome = $self->getParamValue("previousFullProteome");
  my $cachedCoreBestReps = $self->getParamValue("cachedCoreBestReps");
  my $cachedResidualBestReps = $self->getParamValue("cachedResidualBestReps");
  my $cachedCoreStats = $self->getParamValue("cachedCoreStats");
  my $cachedPeripheralStats = $self->getParamValue("cachedPeripheralStats");
  my $cachedIntraGroupBlastFile = $self->getParamValue("cachedIntraGroupBlastFile");
  my $cachedResidualStats = $self->getParamValue("cachedResidualStats");
  my $cachedIntraResidualGroupBlastFile = $self->getParamValue("cachedIntraResidualGroupBlastFile");

  my $buildVersion = $self->getSharedConfig("buildVersion");

  my $resultsDirectory = $self->getParamValue("clusterResultDir");
  my $configPath = join("/", $self->getWorkflowDataDir(),  $self->getParamValue("analysisDir"), $self->getParamValue("configFileName"));

  my $workingDirRelativePath = $self->getParamValue("workingDirRelativePath");

  my $updatedStableGroupsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $updatedStableGroups);
  my $droppedMemberGroupsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $droppedMemberGroups);
  my $groupAssignmentsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $groupAssignments);
  my $changedOrNewProteomesFastaInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $changedOrNewProteomesFasta);
  my $fullProteomeInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $fullProteome);
  my $previousFullProteomeInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $previousFullProteome);
  my $cachedCoreBestRepsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $cachedCoreBestReps);
  my $cachedResidualBestRepsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $cachedResidualBestReps);
  my $cachedCoreStatsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $cachedCoreStats);
  my $cachedPeripheralStatsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $cachedPeripheralStats);
  my $cachedIntraGroupBlastFileInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $cachedIntraGroupBlastFile);
  my $cachedResidualStatsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $cachedResidualStats);
  my $cachedIntraResidualGroupBlastFileInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $cachedIntraResidualGroupBlastFile);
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
    entry = \"incrementalTouchedGroupsEntry\"
    outputDir = \"$resultsDirectoryInNextflowWorkingDirOnCluster\"
    updatedStableGroups = \"$updatedStableGroupsInNextflowWorkingDirOnCluster\"
    droppedMemberGroups = \"$droppedMemberGroupsInNextflowWorkingDirOnCluster\"
    groupAssignments = \"$groupAssignmentsInNextflowWorkingDirOnCluster\"
    changedOrNewProteomesFasta = \"$changedOrNewProteomesFastaInNextflowWorkingDirOnCluster\"
    fullProteome = \"$fullProteomeInNextflowWorkingDirOnCluster\"
    previousFullProteome = \"$previousFullProteomeInNextflowWorkingDirOnCluster\"
    cachedCoreBestReps = \"$cachedCoreBestRepsInNextflowWorkingDirOnCluster\"
    cachedResidualBestReps = \"$cachedResidualBestRepsInNextflowWorkingDirOnCluster\"
    cachedCoreStats = \"$cachedCoreStatsInNextflowWorkingDirOnCluster\"
    cachedPeripheralStats = \"$cachedPeripheralStatsInNextflowWorkingDirOnCluster\"
    cachedIntraGroupBlastFile = \"$cachedIntraGroupBlastFileInNextflowWorkingDirOnCluster\"
    cachedResidualStats = \"$cachedResidualStatsInNextflowWorkingDirOnCluster\"
    cachedIntraResidualGroupBlastFile = \"$cachedIntraResidualGroupBlastFileInNextflowWorkingDirOnCluster\"
    buildVersion = $buildVersion
    orthoFinderDiamondOutputFields = \"qseqid sseqid pident length mismatch gapopen qstart qend sstart send evalue bitscore\"
}

process {
  beforeScript = 'module load apptainer/1.4.1 && unset LD_LIBRARY_PATH'
  executor = \'$executor\'
  queue = \'$queue\'
  withName: \'selfDiamondGroup\' {
    errorStrategy = { task.exitStatus in 130..140 ? \'retry\' : \'finish\' }
    clusterOptions = {
      (task.attempt > 1 && task.exitStatus in 130..140)
        ? \'-M 30000 -R \"rusage [mem=30000] span[hosts=1]\"\'
        : \'-M 35000 -R \"rusage [mem=35000] span[hosts=1]\"\'
    }
  }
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
