package ApiCommonWorkflow::Main::WorkflowSteps::CheckOrthoFinderRebuildMode;

@ISA = (ApiCommonWorkflow::Main::WorkflowSteps::WorkflowStep);
use strict;
use ApiCommonWorkflow::Main::WorkflowSteps::WorkflowStep;

# Combines two independently-computed signals -- "did core change"
# (CheckOrthomclBuildVersion.pm's coreChangedFile) and "did peripheral change"
# (CreatePeripheralOutdatedOrganisms.pm's skipIfFile / doNotDoAnalysis) -- into
# the two single-file gates orthomclPeripheralWorkflow.xml's two mutually
# exclusive subgraphs each need (skipIfFile only supports one file per
# subgraph):
#
#   core changed (peripheral changed or not) -> run full rebuild only
#   core unchanged, peripheral unchanged     -> skip both (nothing to do)
#   core unchanged, peripheral changed       -> run incremental only
#
# coreChangedFile is checked first, ahead of peripheralUnchangedFile: once core
# changes, every peripheral organism's "best hit to core" result is invalid
# regardless of whether that organism's own proteome changed (orthomclPeripheralWorkflow.xml's
# own copyPeripheralProteomes step stages the full peripheral proteome set
# unconditionally, every release, specifically so this case always has something
# valid to run against), so a core-only change must still force the full rebuild --
# never fall through to "skip both" just because nothing changed on the peripheral
# side itself.

sub run {
  my ($self, $test, $undo) = @_;

  my $workflowDataDir = $self->getWorkflowDataDir();
  my $coreChangedFile = join("/", $workflowDataDir, $self->getParamValue("coreChangedFile"));
  my $peripheralUnchangedFile = join("/", $workflowDataDir, $self->getParamValue("peripheralUnchangedFile"));
  my $skipFullRebuildFile = join("/", $workflowDataDir, $self->getParamValue("skipFullRebuildFile"));
  my $skipIncrementalFile = join("/", $workflowDataDir, $self->getParamValue("skipIncrementalFile"));

  if ($undo) {
    $self->runCmd(0, "rm -f $skipFullRebuildFile $skipIncrementalFile");
  }
  elsif ($test) {
    $self->runCmd(0, "touch $skipIncrementalFile");
  }
  else {
    if (-e $coreChangedFile) {
      $self->runCmd(0, "touch $skipIncrementalFile");
    }
    elsif (-e $peripheralUnchangedFile) {
      $self->runCmd(0, "touch $skipFullRebuildFile");
      $self->runCmd(0, "touch $skipIncrementalFile");
    }
    else {
      $self->runCmd(0, "touch $skipFullRebuildFile");
    }
  }
}

1;
