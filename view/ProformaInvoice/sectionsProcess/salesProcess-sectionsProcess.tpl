<div class="card shadow" style="margin-top: 3px">
    <div class="row">
        <div class="card-body">
            <div class="col-md-12">
                <div class="wizard-vertical">
                    {foreach $stepsConfig as $key => $stepConfig}
                        <h3>
                            <span class="fonticon-wrap mr-1">
                                <i class="bx {$stepConfig['icon']}"></i>
                            </span>
                            <span class="icon-title">
                                <span class="d-block"
                                      data-stepnumber="{$key + 1}">{$stepConfig['title']}</span>
                                <small class="text-muted">{$stepConfig['description']}</small>
                            </span>
                        </h3>

                        <fieldset class="pt-0 wizard-content-modern">

                            {if isset($stepConfig['conditions'])}

                                {$stepValidation = true}

                                {foreach $stepConfig['conditions'] as $stepCondition}

                                    {if !$stepCondition['condition']}

                                        <div class="wizard-condition-modern">
                                            <div class="wizard-condition-icon">
                                                <i class="bx bx-error-circle"></i>
                                            </div>

                                            <div class="wizard-condition-content">
                                                <strong>عدم امکان انجام عملیات</strong>
                                                <span>{$stepCondition['errorMessage']}</span>
                                            </div>
                                        </div>

                                        {$stepValidation = false}
                                        {break}

                                    {/if}

                                {/foreach}

                                {if $stepValidation}

                                    <div class="wizard-section-divider">
                <span class="wizard-section-icon">
                    <i class="bx bx-layer"></i>
                </span>
                                        <span>{$stepConfig['title']}</span>
                                    </div>

                                    <div class="wizard-section-content">
                                        {include $stepConfig['stepFile']}
                                    </div>

                                {/if}

                            {else}

                                <div class="wizard-section-divider">
            <span class="wizard-section-icon">
                <i class="bx bx-layer"></i>
            </span>
                                    <span>{$stepConfig['title']}</span>
                                </div>

                                <div class="wizard-section-content">
                                    {include $stepConfig['stepFile']}
                                </div>

                            {/if}

                        </fieldset>

                    {/foreach}
                </div>
            </div>
        </div>
    </div>
</div>



