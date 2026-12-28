Shader "Hidden/Exmod/Arena"
{
    Properties
    {
        _MainTex("Portrait", 2D) = "black" {}
        _Distance("Distance", 2D) = "black" {}
    }

HLSLINCLUDE
#pragma target 3.5
#include "../Prints/Screen.hlsl"
#include "../Prints/Arena.hlsl"
ENDHLSL

    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" }
        ZTest Always ZWrite Off Cull Off

        Pass
        {
            Name "Rally"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragRally
            ENDHLSL
        }

        Pass
        {
            Name "Tenpin"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragTenpin
            ENDHLSL
        }

        Pass
        {
            Name "Fastball"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragFastball
            ENDHLSL
        }

        Pass
        {
            Name "CueTable"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragCueTable
            ENDHLSL
        }

        Pass
        {
            Name "Ringside"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragRingside
            ENDHLSL
        }

        Pass
        {
            Name "Swish"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragSwish
            ENDHLSL
        }

        Pass
        {
            Name "LapPool"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragLapPool
            ENDHLSL
        }

        Pass
        {
            Name "Podium"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragPodium
            ENDHLSL
        }
    }
}
