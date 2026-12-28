Shader "Hidden/Exmod/Atelier"
{
    Properties
    {
        _MainTex("Portrait", 2D) = "black" {}
        _Distance("Distance", 2D) = "black" {}
    }

HLSLINCLUDE
#pragma target 3.5
#include "../Prints/Screen.hlsl"
#include "../Prints/Atelier.hlsl"
ENDHLSL

    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" }
        ZTest Always ZWrite Off Cull Off

        Pass
        {
            Name "GrandDrape"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragGrandDrape
            ENDHLSL
        }

        Pass
        {
            Name "Moonwalk"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragMoonwalk
            ENDHLSL
        }

        Pass
        {
            Name "Sirocco"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragSirocco
            ENDHLSL
        }

        Pass
        {
            Name "Medusa"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragMedusa
            ENDHLSL
        }

        Pass
        {
            Name "Citrus"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragCitrus
            ENDHLSL
        }

        Pass
        {
            Name "Blueprint"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragBlueprint
            ENDHLSL
        }

        Pass
        {
            Name "Marbling"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragMarbling
            ENDHLSL
        }

        Pass
        {
            Name "Maneki"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragManeki
            ENDHLSL
        }
    }
}




