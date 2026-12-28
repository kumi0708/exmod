sampler2D _Distance;

float RandomCell(float2 p)
{
    float3 q = frac(p.xyx * float3(.1031,.1030,.0973));
    q += dot(q, q.yzx + 33.33);
    return frac((q.x + q.y) * q.z);
}

float Beam(float x, float falloff) { return exp2(-abs(x) * falloff); }

float Segment(float2 p, float2 a, float2 b)
{
    float2 d = b-a;
    return length(p-a-d*saturate(dot(p-a,d)/max(dot(d,d),1e-6)));
}

// Five rows of three bits, ordered from dim punctuation to dense type.
float4 FragPhosphor(float2 p : TEXCOORD0) : SV_Target
{
    float2 pitch = float2(5,7)*Pixel;
    float2 id = floor(p/pitch);
    float2 f = Portrait((id+.5)*pitch);
    float sweep = frac(id.y/54 + _Clock*.35 + RandomCell(id.x)*3);
    float glow = exp2(-6*sweep);
    float l = saturate(.1 + f.x*1.1);
    uint bits = l<.25 ? 2 : l<.39 ? 1040 : l<.5 ? 1488 :
                l<.64 ? 21589 : l<.78 ? 31599 : 24445;
    if (f.y<.5) bits = RandomCell(id+floor(_Clock*4))<.5 ? 29850 : 11415;
    int2 xy = int2(frac(p/pitch)*float2(5,7));
    float glyph = (bits >> (xy.y*3+xy.x)) & 1u;
    glyph *= xy.x<3 && xy.y<5;
    float3 phosphor = lerp(float3(.01,.65,.18),float3(.7,1,.8),l*l);
    float3 fg = phosphor*(.13*l*l+glyph*(.22+l)) + .08*glow;
    return Print(lerp(float3(.01,.55,.23)*glow*glyph,fg,f.y));
}

float4 FragThermograph(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float h = saturate(.14 + f.x*.85 + .1*sin(8*p.y+_Clock*2));
    float3 c = lerp(float3(.014,.002,.12),float3(.52,.005,.23),smoothstep(.05,.46,h));
    c = lerp(c,float3(1,.16,.006),smoothstep(.42,.63,h));
    c = lerp(c,float3(1,.85,.04),smoothstep(.61,.82,h));
    c = lerp(c,1,smoothstep(.8,.98,h));
    float2 q = p-Anchor();
    float bar = Edge(Box(p-float2(.76,0),float2(.014,.32)));
    float3 bg = float3(.006,.009,.055)+.035*Stripe(p.y*10,.018);
    c = lerp(bg,c,f.y);
    float v = saturate(1.55*p.y+.5);
    c = lerp(c,saturate(float3(3*v-.45,3*v-1.55,1-2*v+4*max(v-.8,0))),bar);
    float2 d = abs(q);
    float reticle = Edge(abs(max(d.x,d.y)-.085)-.002)*step(.049,min(d.x,d.y));
    return Print(c+.75*reticle+.18*Beam(p.y-Saw(_Clock*.4),180));
}

float4 FragPenthouse(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float3 sky = lerp(float3(1,.24,.09),float3(.13,.018,.19),smoothstep(-.25,.48,p.y));
    sky += float3(.95,.72,.25)*Edge(length(p-float2(-.47,.17))-.122);
    float3 city = sky;
    for (int i=0;i<3;i++)
    {
        float2 q = (p+float2(_Clock*.012*(i+1),.5)) * (12-i*2);
        float id = floor(q.x);
        float roof = (1.02-.27*i)*(.32+.68*RandomCell(float2(id,i)))*(12-i*2);
        float2 w = q*float2(6,5);
        float lit = RandomCell(floor(w)+i*19);
        float glass = Edge(Box(Tile(w),float2(.26,.31)))*step(.48,lit);
        float3 light = lerp(float3(.07,.45,.7),float3(1,.46,.1),step(.77,lit));
        float3 block = float3(.075,.028,.105)/(1+i*3)+glass*light*(.65+.25*sin(4*_Clock+lit*60));
        city = lerp(city,block,Edge(max(q.y-roof,abs(Saw(q.x-.5))-.48)));
    }
    float3 exposure = city*(.22+f.x)+float3(.98,.67,.48)*f.x*f.x;
    return Print(lerp(sky*.53+city*.12,exposure,f.y));
}

float4 FragUnzip(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float2 q = p-float2(Anchor().x,.29*sin(1.6*_Clock));
    float x = abs(q.x)-.48*max(q.y,0);
    float3 fabric = lerp(float3(.014,.028,.07),float3(.04,.27,.72)*(.18+f.x),f.y);
    fabric *= .78+.22*Stripe((p.x+p.y)*74,.5);
    float3 lining = lerp(float3(.83,.015,.037),float3(1,.67,.28),f.x*f.y);
    float3 c = lerp(fabric,lining,Edge(x));
    c *= 1-.74*Edge(abs(x)-.028);
    float tooth = Edge(Box(float2(x-.01,Saw(p.y*36+.5*step(0,q.x))/36),float2(.014,.006)));
    c = lerp(c,float3(1,.82,.47)*(.38+.62*Beam(x-.012,110)),tooth);
    float2 tab = Turn(q+float2(0,.055),.24*sin(_Clock*5));
    float buckle = min(Box(q,float2(.042,.036)),abs(Box(tab,float2(.019,.061)))-.008);
    return Print(lerp(c,float3(.97,.75,.41)*(.42+.58*Beam(tab.x+.01,42)),Edge(buckle)));
}

float4 FragSonogram(float2 p : TEXCOORD0) : SV_Target
{
    float2 q = p-float2(.4*Anchor().x,.72);
    float a = atan2(q.x,-q.y), r = length(q);
    float scan = .84*sin(_Clock*2);
    float2 f = Portrait(p);
    float grain = RandomCell(floor(float2(a*320,r*310))+floor(_Clock*12));
    float echo = Beam(tex2D(_Distance,Source(p)).r,120);
    float pulse = Beam(a-scan,18);
    float amp = (.04 + f.y*(.04+f.x*f.x)+.56*echo)*(.34+grain)*(1+1.6*pulse);
    float rim = min(1.19-r,.9-abs(a));
    float trace = Stripe(r*10,.026)+Stripe(a*6,.018);
    float3 c = float3(.003,.012,.016)+float3(.37,.93,.87)*
        (Edge(-rim)*(amp+.075*trace+.15*Beam(a-scan,300))+.62*Beam(rim,360));
    c += .55*Stripe(r*32,.19)*Edge(abs(abs(a)-.92)-.012);
    return Print(c);
}

// Connect each star to the next column and row, including across cell borders.
float2 StarAt(float2 id)
{
    float seed = RandomCell(id)*Tau;
    return id+.5+.33*sin(float2(seed,seed*7)+_Clock*.56);
}

float4 FragEphemeris(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float2 q = p*10+.6*Anchor();
    float3 c = float3(.006,.004,.037)+float3(.18,.096,.46)*f.y*(.16+f.x*f.x);
    float stars = 0, links = 0;
    for (int j=-1;j<=1;j++)
    for (int i=-1;i<=1;i++)
    {
        float2 id = floor(q)+float2(i,j);
        float2 a = StarAt(id);
        float2 d = abs(q-a);
        float mag = .32+.68*RandomCell(id+7);
        stars += mag*(Beam(length(d),14)+Beam(min(d.x,d.y),95)*Beam(max(d.x,d.y),6));
        float dist = min(Segment(q,a,StarAt(id+float2(1,0))),Segment(q,a,StarAt(id+float2(0,1))));
        links += Beam(dist,85);
    }
    c += float3(1,.73,.39)*(stars*(.27+f.y*2)+links*f.y*.53);
    c += float3(.47,.31,1)*Beam(tex2D(_Distance,Source(p)).r,230);
    return Print(c);
}

float4 FragPianola(float2 p : TEXCOORD0) : SV_Target
{
    float2 uv = Canvas(p);
    float key = floor(uv.x*35);
    float x = frac(uv.x*35);
    float2 f = Portrait(p);
    float2 score = float2(key, (p.y-_Clock*.28)*7);
    float seed = RandomCell(floor(score));
    float2 note = float2(x-.5,frac(score.y)-.5);
    float ink = Edge(Box(note,float2(.39,.16+.28*seed))-.04);
    float3 tint = .5+.48*cos(key*.19+float3(0,2,4));
    float3 c = float3(.012,.007,.026)+.025*step(.95,x);
    c += tint*f.y*(.13+f.x)*(.36+ink*step(.25,seed));
    float2 keyPos = float2(((key+.5)/35-.5)*Aspect,-.34);
    float hit = Mask(keyPos)*(.5+.5*sin(key*4-_Clock*7));
    float blackKey = fmod(key,7);
    float black = abs(x-.5)>.31 && uv.y>.061 && blackKey!=2 && blackKey!=6;
    float3 ivory = lerp(.84,tint,hit)*step(.045,x);
    c = lerp(c,lerp(ivory,.016,black),Edge(uv.y-.16));
    return Print(c+tint*Beam(uv.y-.16,65)*(.26+hit));
}

float4 FragLunaMoth(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float2 q = p-float2(Anchor().x,.02);
    q.x = abs(q.x)/(.87+.13*cos(_Clock*4));
    float2 u = Turn(q,-.48);
    float2 v = Turn(q,.63);
    float fore = length((u-float2(.42,0))/float2(.43,.19));
    float hind = length((v-float2(.32,0))/float2(.32,.17));
    float r = min(fore,hind);
    float veins = Beam(Saw(atan2(q.y,q.x+.0001)*8+.32*r),20);
    float3 wing = lerp(float3(.01,.39,.27),float3(.76,.96,.31),r);
    wing *= 1-.65*veins;
    wing *= 1-.76*Edge(abs(r-.89)-.038);
    float eye = min(length(u-float2(.61,0)),length(v-float2(.42,0)));
    wing = lerp(wing,float3(.98,.41,.027),Edge(eye-.076));
    wing = lerp(wing,float3(.012,.01,.04),Edge(eye-.055));
    wing += Beam(eye-.029,350);
    float3 bg = float3(.009,.026,.046)+float3(.05,.13,.09)*Beam(length(q),4);
    float3 c = lerp(bg,wing,Edge(r-1));
    float3 body = lerp(float3(.024,.008,.045),float3(.97,.65,.37),f.x*f.x);
    return Print(lerp(c,body,f.y));
}
