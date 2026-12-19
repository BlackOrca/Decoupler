<?php

declare(strict_types=1);

class Decoupler extends IPSModule
{
    private const SUPPORTED_TYPES = [VARIABLETYPE_BOOLEAN, VARIABLETYPE_INTEGER, VARIABLETYPE_FLOAT];

    public function Create()
    {
        //Never delete this line!
        parent::Create();

        $this->RegisterPropertyInteger('Source', 0);

        $this->RegisterPropertyBoolean('IsLowFilterActive', false);
        $this->RegisterPropertyFloat('LowFilterValue', 0);

        $this->RegisterPropertyBoolean('IsHighFilterActive', false);
        $this->RegisterPropertyFloat('HighFilterValue', 0);

        $this->RegisterPropertyBoolean('IsMaxValueChangeActive', false);
        $this->RegisterPropertyFloat('MaxValueChange', 0);

        $this->RegisterPropertyString('ListOfIgnoreValues', '');

        $this->RegisterAttributeInteger('SelectedType', 1);
        $this->RegisterPropertyBoolean('IsSelectedTypeLocked', false);

        $this->RegisterPropertyBoolean('UseValueInverting', false);
    }

    public function Destroy()
    {
        //Never delete this line!
        parent::Destroy();
    }

    public function ApplyChanges()
    {
        //Never delete this line!
        parent::ApplyChanges();

        $sourceId = $this->ReadPropertyInteger('Source');

        //Unregister first: messages and references of the previous source
        foreach ($this->GetMessageList() as $senderID => $messages) {
            foreach ($messages as $message) {
                $this->UnregisterMessage($senderID, $message);
            }
        }
        foreach ($this->GetReferenceList() as $referenceID) {
            $this->UnregisterReference($referenceID);
        }

        if (!IPS_VariableExists($sourceId)) {
            $this->SetStatus(200);
            return;
        }

        if (!in_array(IPS_GetVariable($sourceId)['VariableType'], self::SUPPORTED_TYPES)) {
            $this->SetStatus(201);
            return;
        }

        $this->SetStatus(102);

        $this->MaintainValueVariable($sourceId);

        //Register
        $this->RegisterMessage($sourceId, VM_UPDATE);
        $this->RegisterReference($sourceId);

        $this->Filter();
        $this->UpdatePreview();
    }

    public function MessageSink($TimeStamp, $SenderID, $Message, $Data)
    {
        $this->SendDebug('Sender ' . $SenderID, 'Message ' . $Message, 0);

        if ($Message === VM_UPDATE) {
            $this->Filter();
            $this->UpdatePreview();
        }
    }

    public function RequestAction($Ident, $Value)
    {
        //Callbacks of the configuration form
        switch ($Ident) {
            case 'SourceChanged':
                $this->UpdateFilterVisibility((int) $Value);
                break;
            case 'ToggleLowFilter':
                $this->UpdateFormField('LowFilterValue', 'enabled', (bool) $Value);
                break;
            case 'ToggleHighFilter':
                $this->UpdateFormField('HighFilterValue', 'enabled', (bool) $Value);
                break;
            case 'ToggleMaxValueChange':
                $this->UpdateFormField('MaxValueChange', 'enabled', (bool) $Value);
                break;
            default:
                throw new Exception('Invalid Ident');
        }
    }

    /**
     * Kept for compatibility with older forms and scripts (DC_VariableSelected).
     */
    public function VariableSelected(int $ident): bool
    {
        $this->SendDebug('VariableSelected', 'Ident: ' . $ident, 0);
        $this->UpdateFilterVisibility($ident);

        return true;
    }

    public function GetConfigurationForm()
    {
        $form = json_decode(file_get_contents(__DIR__ . '/form.json'), true);

        $this->SetFormField($form['elements'], 'FilterPanel', 'visible', $this->IsNumberVariable($this->ReadPropertyInteger('Source')));
        $this->SetFormField($form['elements'], 'LowFilterValue', 'enabled', $this->ReadPropertyBoolean('IsLowFilterActive'));
        $this->SetFormField($form['elements'], 'HighFilterValue', 'enabled', $this->ReadPropertyBoolean('IsHighFilterActive'));
        $this->SetFormField($form['elements'], 'MaxValueChange', 'enabled', $this->ReadPropertyBoolean('IsMaxValueChangeActive'));

        $preview = $this->GetPreviewCaptions();
        $this->SetFormField($form['actions'], 'PreviewSource', 'caption', $preview['PreviewSource']);
        $this->SetFormField($form['actions'], 'PreviewValue', 'caption', $preview['PreviewValue']);

        return json_encode($form);
    }

    private function Filter(): bool
    {
        $sourceId = $this->ReadPropertyInteger('Source');

        if (!IPS_VariableExists($sourceId) || $this->GetValueVariableID() === false) {
            return false;
        }

        $sourceValue = GetValue($sourceId);

        if ($this->IsNumberType($this->ReadAttributeInteger('SelectedType'))) {
            if (!$this->FilterNumber($sourceValue)) {
                return false;
            }
            //Kept in memory only: it changes with every value and must not be written to the settings each time
            $this->SetBuffer('LastAcceptedValue', json_encode((float) $sourceValue));
        }

        return $this->Map($sourceValue);
    }

    private function FilterNumber($value): bool
    {
        $ignoreValues = json_decode($this->ReadPropertyString('ListOfIgnoreValues'));
        if (is_array($ignoreValues)) {
            foreach ($ignoreValues as $ignoreValue) {
                if ($value == $ignoreValue->Value) {
                    return false;
                }
            }
        }

        if ($this->ReadPropertyBoolean('IsMaxValueChangeActive')) {
            //Compare with the last accepted source value, so switching the inverting on or off does not block the filter
            $lastValue = $this->GetLastAcceptedValue();
            if ($lastValue !== null) {
                $maxChange = $this->ReadPropertyFloat('MaxValueChange');
                $this->SendDebug('MaxChange', 'last: ' . $lastValue . ', new: ' . $value . ', max: ' . $maxChange, 0);
                if (abs($lastValue - $value) > $maxChange) {
                    return false;
                }
            }
        }

        if ($this->ReadPropertyBoolean('IsLowFilterActive')) {
            if ($value <= $this->ReadPropertyFloat('LowFilterValue')) {
                return false;
            }
        }

        if ($this->ReadPropertyBoolean('IsHighFilterActive')) {
            if ($value >= $this->ReadPropertyFloat('HighFilterValue')) {
                return false;
            }
        }

        return true;
    }

    private function Map($value): bool
    {
        $oldValue = $this->GetValue('Value');
        $selectedType = $this->ReadAttributeInteger('SelectedType');

        if (!$this->ReadPropertyBoolean('UseValueInverting')) {
            $newValue = $value;
        } elseif ($this->IsNumberType($selectedType)) {
            $newValue = $value * -1;
        } elseif ($selectedType == VARIABLETYPE_BOOLEAN) {
            $newValue = !$value;
        } else {
            return true;
        }

        if ($newValue != $oldValue) {
            $this->SetValue('Value', $newValue);
        }

        return true;
    }

    private function MaintainValueVariable(int $sourceId): void
    {
        if ($this->ReadPropertyBoolean('IsSelectedTypeLocked')) {
            return;
        }

        //Get variable infos to define the output value type and profile
        $sourceInfo = IPS_GetVariable($sourceId);

        $variableProfile = '';
        if ($sourceInfo['VariableCustomProfile'] != '') {
            $variableProfile = $sourceInfo['VariableCustomProfile'];
        } elseif ($sourceInfo['VariableProfile'] != '') {
            $variableProfile = $sourceInfo['VariableProfile'];
        }

        //Only recreate the variable if the type changed, otherwise ID, links and archive data would be lost
        $valueId = $this->GetValueVariableID();
        if ($valueId !== false && IPS_GetVariable($valueId)['VariableType'] != $sourceInfo['VariableType']) {
            $this->UnregisterVariable('Value');
            $this->SetBuffer('LastAcceptedValue', '');
        }

        switch ($sourceInfo['VariableType']) {
            case VARIABLETYPE_BOOLEAN:
                $this->RegisterVariableBoolean('Value', 'Value', $variableProfile, 0);
                break;
            case VARIABLETYPE_INTEGER:
                $this->RegisterVariableInteger('Value', 'Value', $variableProfile, 0);
                break;
            case VARIABLETYPE_FLOAT:
                $this->RegisterVariableFloat('Value', 'Value', $variableProfile, 0);
                break;
            default:
                return;
        }

        $this->WriteAttributeInteger('SelectedType', $sourceInfo['VariableType']);
    }

    /**
     * Last source value that passed all filters. After a restart the buffer is empty, then it is derived
     * from the decoupled variable. A new decoupled variable that was never written has no reference value,
     * so its first value is taken over.
     */
    private function GetLastAcceptedValue(): ?float
    {
        $buffer = $this->GetBuffer('LastAcceptedValue');
        if ($buffer !== '') {
            return (float) json_decode($buffer);
        }

        $valueId = $this->GetValueVariableID();
        if ($valueId === false || IPS_GetVariable($valueId)['VariableUpdated'] == 0) {
            return null;
        }

        $lastValue = (float) GetValue($valueId);
        if ($this->ReadPropertyBoolean('UseValueInverting')) {
            $lastValue = $lastValue * -1;
        }

        return $lastValue;
    }

    /**
     * @return int|false
     */
    private function GetValueVariableID()
    {
        return @$this->GetIDForIdent('Value');
    }

    private function IsNumberType(int $type): bool
    {
        return $type == VARIABLETYPE_INTEGER || $type == VARIABLETYPE_FLOAT;
    }

    private function IsNumberVariable(int $variableId): bool
    {
        return $variableId > 0 && IPS_VariableExists($variableId) && $this->IsNumberType(IPS_GetVariable($variableId)['VariableType']);
    }

    private function UpdateFilterVisibility(int $variableId): void
    {
        $this->UpdateFormField('FilterPanel', 'visible', $this->IsNumberVariable($variableId));
    }

    private function GetPreviewCaptions(): array
    {
        $sourceId = $this->ReadPropertyInteger('Source');
        $valueId = $this->GetValueVariableID();

        $sourceText = IPS_VariableExists($sourceId) ? GetValueFormatted($sourceId) : '-';
        $valueText = $valueId !== false ? GetValueFormatted($valueId) : '-';

        return [
            'PreviewSource' => $this->Translate('Source value') . ': ' . $sourceText,
            'PreviewValue'  => $this->Translate('Decoupled value') . ': ' . $valueText
        ];
    }

    private function UpdatePreview(): void
    {
        foreach ($this->GetPreviewCaptions() as $field => $caption) {
            $this->UpdateFormField($field, 'caption', $caption);
        }
    }

    /**
     * Sets a parameter of a form field, searched by name, also inside panels and layouts.
     */
    private function SetFormField(array &$items, string $name, string $parameter, $value): bool
    {
        foreach ($items as &$item) {
            if (($item['name'] ?? '') === $name) {
                $item[$parameter] = $value;
                return true;
            }
            if (isset($item['items']) && $this->SetFormField($item['items'], $name, $parameter, $value)) {
                return true;
            }
        }

        return false;
    }
}
