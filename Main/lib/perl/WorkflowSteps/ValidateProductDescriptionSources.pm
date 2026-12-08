package ApiCommonWorkflow::Main::WorkflowSteps::ValidateProductDescriptionSources;

@ISA = (ApiCommonWorkflow::Main::WorkflowSteps::WorkflowStep);

# Fail the workflow if this organism has a gene/transcript product-
# description assigned_by source that the GeneProduct_p/TranscriptProduct_p
# ranking hierarchy doesn't know about. Runs immediately before the
# createTable_GeneProduct/createTable_TranscriptProduct steps it protects,
# so a new, unranked source is caught before wrong webready data ships
# rather than after.

use strict;
use ApiCommonWorkflow::Main::WorkflowSteps::WorkflowStep;

sub run {
  my ($self, $test, $undo) = @_;

  my $mode = $self->getParamValue('mode');

  # Only 'child' invocations of this template are scoped to a real organism
  # (organismAbbrev/taxonId are null for the 'parent'/'standard' partition-
  # creation invocation) -- nothing to check per-organism in that case.
  if ($mode ne 'child') {
    $self->log("mode is '$mode', not 'child' -- skipping (no specific organism to validate)");
    return;
  }

  my $organismAbbrev = $self->getParamValue('organismAbbrev');
  my $gusConfigFile = $self->getParamValue('gusConfigFile');

  $gusConfigFile = $self->getWorkflowDataDir() . "/$gusConfigFile";

  # Full path comes straight from stepsShared.prop (productDescriptionSourcesFile),
  # same as sharedNextflowConfig -- not built from manualDeliveryDir here, since
  # one file is shared across every project (the ranking hierarchy it checks
  # against is itself identical across all projects) rather than following a
  # per-organism/per-project manualDelivery layout.
  my $sourcesFile = $self->getSharedConfig('productDescriptionSourcesFile');

  $self->testInputFile('sourcesFile', $sourcesFile);

  my $taxonId = $self->getOrganismInfo($test, $organismAbbrev, $gusConfigFile)->getTaxonId();

  my $args = "--sourcesFile $sourcesFile --organismAbbrev $organismAbbrev --taxonId $taxonId";

  $self->runPlugin($test, $undo, "ApiCommonData::Load::Plugin::ValidateProductDescriptionSources", $args);
}

1;
