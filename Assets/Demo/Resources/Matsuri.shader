Shader "Hidden/Exmod/Matsuri"
{
    Properties
    {
        _MainTex("Portrait", 2D) = "black" {}
        _Distance("Distance", 2D) = "black" {}
    }

HLSLINCLUDE
#pragma target 3.5
#include "../Prints/Screen.hlsl"
#include "../Prints/Matsuri.hlsl"
ENDHLSL

    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" }
        ZTest Always ZWrite Off Cull Off

        Pass
        {
            Name "Hanabi"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragHanabi
            ENDHLSL
        }

        Pass
        {
            Name "Koinobori"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragKoinobori
            ENDHLSL
        }

        Pass
        {
            Name "Daruma"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragDaruma
            ENDHLSL
        }

        Pass
        {
            Name "Seigaiha"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragSeigaiha
            ENDHLSL
        }

        Pass
        {
            Name "Chochin"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragChochin
            ENDHLSL
        }

        Pass
        {
            Name "Orizuru"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragOrizuru
            ENDHLSL
        }

        Pass
        {
            Name "Shoji"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragShoji
            ENDHLSL
        }

        Pass
        {
            Name "Hanaikada"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragHanaikada
            ENDHLSL
        }
    }
}
