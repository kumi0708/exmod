Shader "Hidden/Exmod/Diner"
{
    Properties
    {
        _MainTex("Portrait", 2D) = "black" {}
        _Distance("Distance", 2D) = "black" {}
    }

HLSLINCLUDE
#pragma target 3.5
#include "../Prints/Screen.hlsl"
#include "../Prints/Diner.hlsl"
ENDHLSL

    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" }
        ZTest Always ZWrite Off Cull Off

        Pass
        {
            Name "SunnySide"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragSunnySide
            ENDHLSL
        }

        Pass
        {
            Name "LatteArt"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragLatteArt
            ENDHLSL
        }

        Pass
        {
            Name "Popcorn"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragPopcorn
            ENDHLSL
        }

        Pass
        {
            Name "Honeycomb"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragHoneycomb
            ENDHLSL
        }

        Pass
        {
            Name "SodaPop"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragSodaPop
            ENDHLSL
        }

        Pass
        {
            Name "SushiBar"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragSushiBar
            ENDHLSL
        }

        Pass
        {
            Name "Gelato"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragGelato
            ENDHLSL
        }

        Pass
        {
            Name "PizzaSpin"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragPizzaSpin
            ENDHLSL
        }
    }
}
