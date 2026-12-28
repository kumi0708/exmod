Shader "Hidden/Exmod/Nocturne"
{
    Properties
    {
        _MainTex("Portrait", 2D) = "black" {}
        _Distance("Distance", 2D) = "black" {}
    }

HLSLINCLUDE
#pragma target 3.5
#include "../Prints/Screen.hlsl"
#include "../Prints/Nocturne.hlsl"
ENDHLSL

    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" }
        ZTest Always ZWrite Off Cull Off

        Pass
        {
            Name "PolarNight"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragPolarNight
            ENDHLSL
        }

        Pass
        {
            Name "RoseWindow"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragRoseWindow
            ENDHLSL
        }

        Pass
        {
            Name "Quicksilver"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragQuicksilver
            ENDHLSL
        }

        Pass
        {
            Name "StormRoots"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragStormRoots
            ENDHLSL
        }

        Pass
        {
            Name "KoiPond"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragKoiPond
            ENDHLSL
        }

        Pass
        {
            Name "Monsoon"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragMonsoon
            ENDHLSL
        }

        Pass
        {
            Name "Herbarium"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragHerbarium
            ENDHLSL
        }

        Pass
        {
            Name "Firekeeper"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragFirekeeper
            ENDHLSL
        }
    }
}
