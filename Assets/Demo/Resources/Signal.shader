Shader "Hidden/Exmod/Signal"
{
    Properties
    {
        _MainTex("Portrait", 2D) = "black" {}
        _Distance("Distance", 2D) = "black" {}
    }

HLSLINCLUDE
#pragma target 3.5
#include "../Prints/Screen.hlsl"
#include "../Prints/Signal.hlsl"
ENDHLSL

    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" }
        ZTest Always ZWrite Off Cull Off

        Pass
        {
            Name "Phosphor"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragPhosphor
            ENDHLSL
        }

        Pass
        {
            Name "Thermograph"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragThermograph
            ENDHLSL
        }

        Pass
        {
            Name "Penthouse"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragPenthouse
            ENDHLSL
        }

        Pass
        {
            Name "Unzip"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragUnzip
            ENDHLSL
        }

        Pass
        {
            Name "Sonogram"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragSonogram
            ENDHLSL
        }

        Pass
        {
            Name "Ephemeris"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragEphemeris
            ENDHLSL
        }

        Pass
        {
            Name "Pianola"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragPianola
            ENDHLSL
        }

        Pass
        {
            Name "LunaMoth"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragLunaMoth
            ENDHLSL
        }
    }
}


