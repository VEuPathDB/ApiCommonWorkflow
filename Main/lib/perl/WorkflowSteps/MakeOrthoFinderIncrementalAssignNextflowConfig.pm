package ApiCommonWorkflow::Main::WorkflowSteps::MakeOrthoFinderIncrementalAssignNextflowConfig;

@ISA = (ApiCommonWorkflow::Main::WorkflowSteps::WorkflowStep);

use strict;
use warnings;
use ApiCommonWorkflow::Main::WorkflowSteps::WorkflowStep;

sub run {
  my ($self, $test, $undo) = @_;

  my $clusterWorkflowDataDir = $self->getClusterWorkflowDataDir();
  my $changedOrNewProteomes = $self->getParamValue("changedOrNewProteomes");
  my $fullGroupFile = $self->getParamValue("fullGroupFile");
  my $residualGroupFile = $self->getParamValue("residualGroupFile");
  my $proteinToOrganism = $self->getParamValue("proteinToOrganism");
  my $outdatedOrganisms = $self->getParamValue("outdatedOrganisms");
  my $stableGroupsDatabase = $self->getParamValue("stableGroupsDatabase");
  my $previousFullProteome = $self->getParamValue("previousFullProteome");

  my $buildVersion = $self->getSharedConfig("buildVersion");

  my $resultsDirectory = $self->getParamValue("clusterResultDir");
  my $configPath = join("/", $self->getWorkflowDataDir(),  $self->getParamValue("analysisDir"), $self->getParamValue("configFileName"));

  my $workingDirRelativePath = $self->getParamValue("workingDirRelativePath");

  my $changedOrNewProteomesInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $changedOrNewProteomes);
  my $fullGroupFileInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $fullGroupFile);
  my $residualGroupFileInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $residualGroupFile);
  my $proteinToOrganismInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $proteinToOrganism);
  my $outdatedOrganismsInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $outdatedOrganisms);
  my $stableGroupsDatabaseInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $stableGroupsDatabase);
  my $previousFullProteomeInNextflowWorkingDirOnCluster = $self->relativePathToNextflowClusterPath($workingDirRelativePath, $previousFullProteome);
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
    entry = \"incrementalAssignEntry\"
    outputDir = \"$resultsDirectoryInNextflowWorkingDirOnCluster\"
    changedOrNewProteomes = \"$changedOrNewProteomesInNextflowWorkingDirOnCluster\"
    fullGroupFile = \"$fullGroupFileInNextflowWorkingDirOnCluster\"
    residualGroupFile = \"$residualGroupFileInNextflowWorkingDirOnCluster\"
    proteinToOrganism = \"$proteinToOrganismInNextflowWorkingDirOnCluster\"
    outdatedOrganisms = \"$outdatedOrganismsInNextflowWorkingDirOnCluster\"
    stableGroupsDatabase = \"$stableGroupsDatabaseInNextflowWorkingDirOnCluster\"
    previousFullProteome = \"$previousFullProteomeInNextflowWorkingDirOnCluster\"
    buildVersion = $buildVersion
    orthoFinderDiamondOutputFields = \"qseqid sseqid pident length mismatch gapopen qstart qend sstart send evalue bitscore\"
}

process {
  beforeScript = 'module load apptainer/1.4.1 && unset LD_LIBRARY_PATH'
  executor = \'$executor\'
  queue = \'$queue\'
  withName: \'incrementalDiamond\' {
    errorStrategy = { task.exitStatus in 130..140 ? \'retry\' : \'finish\' }
    clusterOptions = {
      (task.attempt > 1 && task.exitStatus in 130..140)
        ? \'-M 20000 -R \"rusage [mem=20000] span[hosts=1]\"\'
        : \'-M 25000 -R \"rusage [mem=25000] span[hosts=1]\"\'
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
