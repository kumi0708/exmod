using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UIElements;

namespace Rvm.Demo {

[RequireComponent(typeof(PanelRenderer))]
public sealed class DemoView : MonoBehaviour
{
    const float MobileReferenceDpi = 160;

    readonly List<string> _sourceChoices = new();
    PanelRenderer _panelRenderer;
    Image _compositeImage;
    Image _inputImage;
    DropdownField _sourceDropdown;
    VisualElement _controls;
    DropdownField _bankDropdown;
    DropdownField _effectDropdown;
    OutputDisplay _display;
    bool _showControls;
    Texture _compositeTexture;
    Texture _inputTexture;
    int _uiVersion = -1;
    int _selectedSourceIndex = -1;

    internal event Action<int> SourceSelectionChanged;

    internal void Initialize(OutputDisplay display)
    {
        _display = display;
        _uiVersion = -1;
        _panelRenderer = GetComponent<PanelRenderer>();

        // The panel's 96 DPI reference suits a desktop display, but an iPhone
        // 15 Pro Max reports 460 DPI, which scales the layout 4.8x and leaves
        // it a 580 x 270 canvas. Treating a UI pixel as an iOS point (about
        // 1/160 inch) gives the layout room. The check is false in the Editor,
        // so the shared asset is never modified there.
        if (Application.platform == RuntimePlatform.IPhonePlayer)
            _panelRenderer.panelSettings.referenceDpi = MobileReferenceDpi;

        _panelRenderer.RegisterUIReloadCallback(OnUIReload);
    }

    internal void Release()
    {
        if (_panelRenderer != null)
            _panelRenderer.UnregisterUIReloadCallback(OnUIReload);
        _panelRenderer = null;
        _display = null;
        _compositeTexture = null;
        _inputTexture = null;
        UnbindUI();
    }

    internal void SetSources(IReadOnlyList<string> choices, int selectedIndex)
    {
        _sourceChoices.Clear();
        if (choices != null)
        {
            for (var index = 0; index < choices.Count; index++)
                _sourceChoices.Add(choices[index]);
        }
        _selectedSourceIndex = selectedIndex;
        BindSourceDropdown();
    }

    internal void SetSelectedSource(int index)
    {
        _selectedSourceIndex = index;
        if (_sourceDropdown == null) return;
        if (index >= 0 && index < _sourceChoices.Count)
            _sourceDropdown.SetValueWithoutNotify(_sourceChoices[index]);
        else
            _sourceDropdown.SetValueWithoutNotify(string.Empty);
    }

    internal void SetInput(Texture input)
    {
        _inputTexture = input;
        if (_inputImage == null) return;
        _inputImage.image = input;
        if (input == null) return;
        _inputImage.style.aspectRatio = (float)input.width / input.height;
        _inputImage.MarkDirtyRepaint();
    }

    internal void SetImage(Texture composite)
    {
        if (_controls != null && _compositeTexture != composite)
            _controls.style.display = _showControls || composite == null ?
                DisplayStyle.Flex : DisplayStyle.None;
        _compositeTexture = composite;
        if (_compositeImage == null) return;
        _compositeImage.image = composite;

        // The texture's contents change without the element noticing.
        _compositeImage.MarkDirtyRepaint();
    }

    void OnUIReload(PanelRenderer renderer, VisualElement root, int version)
    {
        if (root == null || version == _uiVersion) return;
        _uiVersion = version;

        UnbindUI();
        _compositeImage = root.Q<Image>("compositeImage");
        _inputImage = root.Q<Image>("inputImage");
        _sourceDropdown = root.Q<DropdownField>("sourceDropdown");

        _controls = root.Q("controls");
        _effectDropdown = root.Q<DropdownField>("effectDropdown");
        _bankDropdown = root.Q<DropdownField>("bankDropdown");
        var banks = new List<string>();
        foreach (var name in new[] { "All editions", "GPT-6.3 Astra", "Claude Opus 5.6", "Claude Sonnet 5.6", "Codex / Nocturne", "Codex / Signal", "Codex / Atelier", "Codex / Matsuri", "Codex / Workshop", "Codex / Diner", "Codex / Arena", "Codex / Voyage" })
            banks.Add($"{name}  ·  {_display.Count(banks.Count)}");
        _bankDropdown.choices = banks;
        _bankDropdown.SetValueWithoutNotify(banks[_display.Bank]);
        _bankDropdown.RegisterValueChangedCallback(OnBankChanged);
        BindEffects();
        _effectDropdown.RegisterValueChangedCallback(OnEffectChanged);
        _controls.style.display = _showControls || _compositeTexture == null ?
            DisplayStyle.Flex : DisplayStyle.None;

        _compositeImage.pickingMode = PickingMode.Position;
        _compositeImage.RegisterCallback<ClickEvent>(OnImageClick);
        _compositeImage.scaleMode = ScaleMode.ScaleToFit;
        BindSourceDropdown();
        SetImage(_compositeTexture);
        SetInput(_inputTexture);
    }

    void UnbindUI()
    {
        if (_sourceDropdown != null)
            _sourceDropdown.UnregisterValueChangedCallback(OnSourceDropdownChanged);
        _bankDropdown?.UnregisterValueChangedCallback(OnBankChanged);
        _bankDropdown = null;
        if (_effectDropdown != null)
            _effectDropdown.UnregisterValueChangedCallback(OnEffectChanged);
        _compositeImage?.UnregisterCallback<ClickEvent>(OnImageClick);
        _controls = null;
        _effectDropdown = null;
        _sourceDropdown = null;
        _compositeImage = null;
        _inputImage = null;
    }

    void BindSourceDropdown()
    {
        if (_sourceDropdown == null) return;

        _sourceDropdown.UnregisterValueChangedCallback(OnSourceDropdownChanged);
        _sourceDropdown.choices = new List<string>(_sourceChoices);
        _sourceDropdown.SetEnabled(_sourceChoices.Count > 0);
        SetSelectedSource(_selectedSourceIndex);
        _sourceDropdown.RegisterValueChangedCallback(OnSourceDropdownChanged);
    }

    void OnImageClick(ClickEvent evt)
    {
        _showControls = _controls.style.display.value == DisplayStyle.None;
        _controls.style.display = _showControls ? DisplayStyle.Flex : DisplayStyle.None;
    }

    void BindEffects()
    {
        var bank = _display.Bank;
        var effects = new List<string> { "Shuffle  ·  120 BPM" };
        var first = _display.First(bank);
        for (int i = 0; i < _display.Count(bank); i++)
            effects.Add($"{i + 1:00}  ·  {_display.EffectName(first + i)}");
        _effectDropdown.choices = effects;
        var selected = _display.SelectedEffect;
        _effectDropdown.SetValueWithoutNotify(effects[selected < 0 ? 0 : selected - first + 1]);
    }

    void OnBankChanged(ChangeEvent<string> change)
    {
        _display.SelectBank(_bankDropdown.index);
        BindEffects();
    }

    void OnEffectChanged(ChangeEvent<string> change) =>
        _display.SelectedEffect = _effectDropdown.index == 0 ? -1 :
            _display.First(_display.Bank) + _effectDropdown.index - 1;

    void OnSourceDropdownChanged(ChangeEvent<string> change)
    {
        _selectedSourceIndex = _sourceDropdown.index;
        SourceSelectionChanged?.Invoke(_selectedSourceIndex);
    }
}

} // namespace Rvm.Demo
