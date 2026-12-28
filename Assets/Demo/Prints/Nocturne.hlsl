sampler2D _Distance;
float4 _Hands;

float Field(float2 p) { return tex2D(_Distance, Source(p)).r / _Crop.z; }
float2 Local(float2 uv) { return (uv - _Crop.xy) * float2(Aspect, 1) / _Crop.zw; }

float RandomCell(float2 p)
{
    float3 q = frac(p.xyx * float3(.1031,.1030,.0973));
    q += dot(q, q.yzx + 33.33);
    return frac((q.x + q.y) * q.z);
}

float Noise(float2 p)
{
    float2 i = floor(p), f = frac(p);
    f = f*f*(3-2*f);
    return lerp(lerp(RandomCell(i), RandomCell(i+float2(1,0)), f.x),
                lerp(RandomCell(i+float2(0,1)), RandomCell(i+1), f.x), f.y);
}

float Mist(float2 p)
{
    return .55*Noise(p) + .28*Noise(Turn(p*2.2,.7)) + .17*Noise(p*5.3);
}

float Glow(float d, float k) { return exp2(-abs(d)*k); }
float Grain(float2 p) { return RandomCell(floor(p / Pixel)); }

float4 FragPolarNight(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float2 q = p - Anchor();
    float x = q.x + _Clock*.045;
    float h = q.y - .02 - .095*sin(x*5 + 2*Mist(float2(x*4, .2*_Clock)));
    float curtain = (.18+.82*Noise(float2(135*x, h*1.7))) * Glow(h, h<0 ? 50 : 6);
    float3 sky = lerp(float3(.008,.012,.07),float3(.28,.065,.36),.5-p.y);
    sky += lerp(float3(.03,1,.64),float3(.28,.12,1),smoothstep(.02,.24,h))*curtain;
    sky += step(.9986,Grain(p))*(.45+.3*sin(p.x*80+_Clock));
    float3 landscape = sky;
    for(int i=0;i<4;i++)
    {
        float u = (q.x + _Clock*(.012+.008*i))*4;
        float peak = Mist(float2(u, i*5))*.19 - .18 - i*.054;
        landscape = lerp(landscape,float3(.15,.45,.61)*exp2(-1.6*i),Edge(q.y-peak));
    }
    float3 fg = landscape*(.92+f.x) + pow(f.x,3)*.6*float3(.55,.9,1);
    float3 bg = float3(.19,.32,.54) + p.y*.23 + sky*.55;
    return Print(lerp(bg,fg,f.y) + .12*Glow(Field(p),170));
}

// The gap between the two nearest sites gives the width of the lead came.
float4 FragRoseWindow(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float2 q = p-Anchor();
    float r = length(q);
    float a = atan2(q.y,q.x+1e-6) + _Clock*.07;
    float2 z = p*14 + .14*sin(_Clock+p.yx*12);
    float nearD=9, farD=9, id=0;
    [unroll] for(int j=-1;j<=1;j++)
    [unroll] for(int i=-1;i<=1;i++)
    {
        float2 cell = floor(z)+float2(i,j);
        float2 d = cell+.16+.68*float2(RandomCell(cell),RandomCell(cell+47))-z;
        float v = length(d);
        farD = min(farD,max(v,nearD));
        if(v<nearD) { nearD=v; id=RandomCell(cell+9); }
    }
    float petal = abs(r-.37-.095*cos(12*a));
    float3 jewel = lerp(float3(.012,.045,.52),float3(.75,.015,.18),step(.5,id));
    jewel = lerp(jewel,float3(1,.5,.025),step(.68,abs(cos(a*6)))*step(r,.45));
    float3 gold = lerp(float3(.12,.022,.045),float3(1,.68,.19),saturate(f.x*1.4));
    float3 c = lerp(jewel,gold,f.y)*(.56+id*.45+.23*sin(8*r-_Clock));
    float seam = min((farD-nearD)*.034,min(petal,abs(r-.49)));
    seam = min(seam,abs(Field(p)));
    return Print(lerp(float3(.012,.006,.022), c, smoothstep(.001,.004,seam)) + .05*Grain(p));
}

float Relief(float2 p)
{
    float d = Field(p);
    float l = Lightness(tex2D(_MainTex,Source(p)).rgb);
    return .018*l + .15*sqrt(saturate(-d*3)) + .007*Noise(p*8+_Clock*.32);
}

float4 FragQuicksilver(float2 p : TEXCOORD0) : SV_Target
{
    float2 e = float2(.006,0);
    float2 slope = float2(Relief(p+e)-Relief(p-e), Relief(p+e.yx)-Relief(p-e.yx));
    float3 n = normalize(float3(slope,.012));
    float3 ray = reflect(float3(0,0,-1),n);
    float y = ray.y + .18*sin(ray.x*5+_Clock);
    float3 c = lerp(float3(.075,.025,.16),float3(.14,.44,.7),smoothstep(-.1,.08,y));
    c += float3(.9,.97,1)*Glow(y-.22,7) + float3(1,.33,.09)*Glow(y+.35,9);
    c += .95*smoothstep(.88,.95,abs(ray.x)) + .6*Glow(y+.62,50);
    float d = Field(p);
    float3 bg = lerp(float3(.012,.008,.045),float3(.92,.18,.065),smoothstep(-.25,.34,p.y));
    return Print(lerp(bg,c,Portrait(p).y)+.35*Glow(d,160));
}

float Arc(float2 p, float2 origin, float seed)
{
    float2 q = p-origin;
    float x = abs(q.x);
    float t = floor(_Clock*9);
    float path = sin(x*5+seed)*.14 + .35*(Mist(float2(x*9,t+seed))-.5);
    float y = q.y - path*smoothstep(0,.16,x);
    float d = abs(y);
    for(int i=1;i<=4;i++)
    {
        float u = x-.17*i;
        float twig = abs(y + u*sin(i*8+seed)*1.6 + .065*(Noise(float2(u*75,t+i))-.5));
        d = min(d,twig + max(0,max(-u,u-.22))*.2 + .002);
    }
    return Glow(max(0,d),270)+.35*Glow(y,22);
}

float4 FragStormRoots(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float bolts = Arc(p,Local(_Hands.xy),1) + Arc(p,Local(_Hands.zw),4);
    float cloud = Mist(p*5+_Clock*.24);
    float3 bg = float3(.17,.045,.4)*cloud*cloud;
    float3 c = lerp(bg,float3(.01,.025,.08)+float3(.13,.38,.75)*pow(f.x,2),f.y);
    float energy = bolts*(1-.86*f.y) + Glow(Field(p),100);
    return Print(c + float3(.42,.85,1)*energy*(.8+.45*_Decay));
}

// A fish swims along an ellipse. Its phase also determines occlusion.
float3 Carp(float3 c, float2 p, float phase, float size, float mask)
{
    float2 pos = Anchor()*.52 + float2(.58*cos(phase),.26*sin(phase));
    float2 dir = normalize(float2(-.58*sin(phase),.26*cos(phase)));
    float2 q = Project(p-pos,dir)/size;
    q.y += .19*sin(q.x*4+_Clock*6+phase)*saturate(.48-q.x);
    float body = length(float2(q.x, q.y*(2.9-1.25*q.x)))-.77;
    float tail = max(abs(q.x+.92)-.28,abs(q.y)-.08+.51*(q.x+.66));
    float fins = length(float2(q.x+.02+abs(q.y)*.67,(abs(q.y)-.28)*1.65))-.22;
    float d = min(body,min(tail,fins));
    float3 fish = lerp(float3(.96,.77,.53),float3(.93,.065,.012),
                       smoothstep(.44,.5,Noise(q*4+phase)));
    fish *= 1-.42*abs(q.y) + .12*cos(q.x*47);
    fish = lerp(fish,float3(.01,.02,.025),Edge(length(float2(q.x-.5,abs(q.y)-.115))-.04));
    return lerp(c,fish,Edge(d)*(1-mask*smoothstep(-.2,.2,sin(phase))));
}

float4 FragKoiPond(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float n = Mist(p*6+_Clock*.15);
    float3 water = float3(.006,.07,.09) + float3(.01,.23,.19)*n;
    float3 c = lerp(water,float3(.02,.04,.075)+f.x*float3(.65,.86,.72),f.y);
    for(int i=0;i<5;i++)
        c = Carp(c,p,_Clock*.61+i*Tau/5,.122+.024*sin(i*7),f.y);
    float shine = abs(sin(p.x*13+n*18)+sin(p.y*29-_Clock+n*5));
    return Print(c + .12*Glow(shine,12) + .07*Glow(Field(p),100));
}

// Each column runs at a different speed. Refraction and a pin light share
// the same droplet normal, so highlights stay attached to moving drops.
float3 Drops(float2 p, float scale)
{
    float2 z = p*scale;
    z.y += _Clock*(.6+1.8*RandomCell(floor(z.x).xx));
    float2 id = floor(z);
    float2 q = frac(z)-.5;
    float seed = RandomCell(id);
    q.x += .19*sin(43*seed);
    q.y *= .78;
    float radius = .06+.16*seed;
    float m = smoothstep(0,.04,radius-length(q))*step(.28,seed);
    float light = Glow(length(q+radius*float2(.32,-.4)),38);
    return float3(q*m, m*(light+.25*Glow(length(q)-radius,42)));
}

float4 FragMonsoon(float2 p : TEXCOORD0) : SV_Target
{
    float3 drop = Drops(p,8)+Drops(p+5,21);
    float2 q = p-drop.xy*.22;
    float2 f = Portrait(q);
    float3 c = float3(.006,.015,.055);
    for(int i=0;i<3;i++)
    {
        float2 z = q*(5+i*3)+float2(_Clock*.17*(i+1),i*.35);
        float k = RandomCell(floor(z));
        float d = length(frac(z)-.5)-k*.33;
        c += lerp(float3(.0,.25,.65),float3(1,.16,.035),step(.63,k))
          * (1-smoothstep(-.06,.06,d))*k*k;
    }
    float3 skin = lerp(float3(.008,.014,.046),float3(.23,.69,1),f.x*f.x);
    skin += float3(.95,.18,.08)*smoothstep(.55,.9,f.x);
    return Print(lerp(c,skin,f.y)+drop.z*1.9+.09*Glow(Field(q),100));
}

float Frond(float2 p, float seed)
{
    p.x += .07*sin(4*p.y+_Clock+seed)*p.y;
    float stem = max(abs(p.x)-.003,abs(p.y-.42)-.42);
    float y = p.y-.64*abs(p.x);
    float u = abs(p.x);
    float row = floor(y*17);
    float width = .18*saturate(1-abs(row-5)/9);
    float v = abs(frac(y*17)-.5);
    float blade = max(v-.36*sin(3.14159*saturate(u/max(.001,width))), (u-width)*10);
    blade = max(blade,max(-row,row-13));
    return max(Edge(stem),Edge(blade)*(.65+.35*step(.052,v)));
}

float4 FragHerbarium(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float leaves=0;
    for(int i=0;i<7;i++)
    {
        float2 root = float2((i-3)*.27,-.55);
        float angle = .43*sin(i*5+.3)+.06*sin(_Clock+i);
        leaves = max(leaves,Frond(Turn(p-root,angle)*(1+.38*cos(i*4)),i));
    }
    float3 blue = float3(.008,.038,.19);
    float3 ivory = float3(.94,.87,.62);
    float3 green = float3(.04,.52,.43);
    float3 c = lerp(blue,green,leaves);
    float3 fg = lerp(ivory,blue,smoothstep(.12,.87,f.x));
    fg = lerp(fg,green,leaves*.63);
    return Print(lerp(c,fg,f.y)+.12*(Grain(p)-.5)+.24*Glow(Field(p),120));
}

float4 FragFirekeeper(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float2 flow = float2(p.x,p.y-_Clock*.37);
    float n = Mist(flow*float2(14,5));
    float2 q = p-float2(.1*(n-.5),n*n*.36);
    float heat = saturate(.56-Field(q)*6 + (n-.5)*1.2);
    float3 flame = float3(heat*heat, pow(heat,5)*.52, pow(heat,9)*.09);
    float3 face = float3(.06,.005,.009) + float3(1,.34,.03)*pow(f.x,2.3);
    float3 c = lerp(float3(.028,.003,.017)+flame,face,f.y);
    for(int i=0;i<3;i++)
    {
        float2 z = flow*(13+i*9)+float2(sin(p.y*9+_Clock+i),-_Clock*i*2);
        float spark = RandomCell(floor(z));
        float d = length((frac(z)-.5)*float2(1,.48));
        c += float3(1,.55,.06)*Glow(d,12)*step(.94,spark)*(1.3+_Decay);
    }
    return Print(c + float3(1,.58,.16)*Glow(Field(p),110)*(.5+n));
}

