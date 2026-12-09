package ApiCommonWorkflow::Main::WorkflowSteps::InsertProductFromTabFile;

@ISA = (ApiCommonWorkflow::Main::WorkflowSteps::WorkflowStep);

use strict;
use ApiCommonWorkflow::Main::WorkflowSteps::WorkflowStep;

sub run {
  my ($self, $test, $undo) = @_;

  my $inputFile = $self->getParamValue('inputFile');
  my $organismAbbrev = $self->getParamValue('organismAbbrev');
  my $gusConfigFile = $self->getParamValue('gusConfigFile');

  my $workflowDataDir = $self->getWorkflowDataDir();

  $self->testInputFile('inputFile', "$workflowDataDir/$inputFile");

  # Full path comes straight from stepsShared.prop (productDescriptionSourcesFile) --
  # see ApiCommonData::Load::Plugin::InsertProductFromTabFile, which fails loudly if
  # this file has a new assigned_by source that GeneProduct_p.psql/TranscriptProduct_p.psql's
  # ranking hierarchy doesn't know about yet.
  my $sourcesFile = $self->getSharedConfig('productDescriptionSourcesFile');
  $self->testInputFile('sourcesFile', $sourcesFile);

  my $args = "--file $workflowDataDir/$inputFile"
    . " --organismAbbrev '$organismAbbrev'"
    . " --soGusConfigFile '$gusConfigFile'"
    . " --sourcesFile '$sourcesFile'";

  $self->runPlugin($test, $undo, "ApiCommonData::Load::Plugin::InsertProductFromTabFile", $args);
}

1;
