Shader "Hidden/Exmod/Workshop"
{
    Properties
    {
        _MainTex("Portrait", 2D) = "black" {}
        _Distance("Distance", 2D) = "black" {}
    }

HLSLINCLUDE
#pragma target 3.5
#include "../Prints/Screen.hlsl"
#include "../Prints/Workshop.hlsl"
ENDHLSL

    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" }
        ZTest Always ZWrite Off Cull Off

        Pass
        {
            Name "Clockwork"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragClockwork
            ENDHLSL
        }

        Pass
        {
            Name "Circuitry"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragCircuitry
            ENDHLSL
        }

        Pass
        {
            Name "PinScreen"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragPinScreen
            ENDHLSL
        }

        Pass
        {
            Name "IronDust"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragIronDust
            ENDHLSL
        }

        Pass
        {
            Name "Cradle"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragCradle
            ENDHLSL
        }

        Pass
        {
            Name "Foundry"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragFoundry
            ENDHLSL
        }

        Pass
        {
            Name "ChainDrive"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragChainDrive
            ENDHLSL
        }

        Pass
        {
            Name "WindTunnel"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragWindTunnel
            ENDHLSL
        }
    }
}
