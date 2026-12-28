sampler2D _Distance;
static const float3 Steel = float3(.32,.46,.59);
static const float3 Coal = float3(.008,.01,.016);
static const float3 Brass = float3(.94,.48,.115);

float RandAt(float2 p)
{
    float3 q = frac(p.xyx*float3(.1031,.103,.0973));
    q += dot(q,q.yzx+33.33);
    return frac((q.x+q.y)*q.z);
}

float GlowAt(float d,float k) { return exp2(-abs(d)*k); }
float DistAt(float2 p) { return tex2D(_Distance,Source(p)).r/_Crop.z; }

float3 Gear(float3 c,float2 p,float radius,float speed,float3 metal)
{
    float2 q = p/radius;
    float a = atan2(q.y,q.x+1e-6)/Tau;
    float r = length(q);
    float t = a+_Clock*speed;
    float teeth = max(r-1,abs(Saw(18*t))-.26);
    float spokes = max(r-.78,abs(Saw(6*t))*r-.048);
    float ring = max(.72-r,min(r-.89,teeth));
    float d = max(.09-r,min(min(ring,spokes),r-.26));
    float polish = .37+.24*cos(2*Tau*a+1)+.22*GlowAt(d,32);
    c = lerp(c,metal*polish,Edge(d));
    return lerp(c,Steel*(.3+GlowAt(q.y-.032,25)),Edge(r-.087));
}

float4 FragClockwork(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float3 c = Coal+float3(.082,.026,.009)*f.y;
    float2 q = p-.38*Anchor();
    for(int i=0;i<2;i++)
    {
        float2 u = float2(q.x*(i==0 ? 1 : -1),q.y);
        c = Gear(c,u-float2(.56,.19),.286,.052,Brass);
        c = Gear(c,u-float2(.45,-.233),.18,-.083,Steel);
        c = Gear(c,u-float2(.75,-.21),.138,.11,Brass);
    }
    float3 face = Brass*(.09+f.x*f.x);
    return Print(lerp(c,face,f.y)+Brass*GlowAt(DistAt(p),163));
}

float4 FragCircuitry(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float2 q = p-Anchor();
    float x = abs(q.x);
    float3 c = float3(.004,.046,.034);
    // Diagonal fan-out between the processor and two banks of contacts.
    float lane = (abs(q.y)-clamp(x-.24,0,.19))*31;
    float id = floor(lane+.5);
    float endX = .54+.26*RandAt(float2(id,sign(q.x)));
    float pad = length(float2(x-endX,Saw(lane)/31));
    float track = max(abs(Saw(lane))-.092,x-endX);
    float pulse = GlowAt(Saw(x-_Clock*.47+id*.21),19);
    c += float3(.038,.51,.26)*(.56+2*pulse)*Edge(track);
    c = lerp(c,Brass,Edge(pad-.012));
    c = lerp(c,Coal,Edge(pad-.005));
    float chip = Box(q,float2(.235,.25));
    c = lerp(c,Steel,Edge(max(chip-.042,abs(Saw(q.y*31))-.24)));
    c = lerp(c,Coal+.08*GlowAt(chip,100),Edge(chip));
    float3 face = float3(.08,1,.51)*(.045+f.x*f.x);
    float etched = Stripe((p.x+p.y)*73,.27);
    c = lerp(c,face*(.51+.49*etched),f.y*.93);
    return Print(c+Brass*GlowAt(DistAt(p),230));
}

float4 FragPinScreen(float2 p : TEXCOORD0) : SV_Target
{
    float3 c = Coal;
    float2 grid = p*40;
    float2 cell = floor(grid);
    // Visit lower rows last. A pin may project across four neighbours
    // before its cap obscures the shaft behind it.
    for(int i=0;i<=4;i++)
    {
        float2 id = cell-float2(0,i);
        float2 center = clamp(Anchor(),float2(-.12,-.12),float2(.12,.12));
        float2 f = Portrait(center+(id+.5)*(.76/40));
        float h = f.y*(.48+3.3*f.x)*(.79+.18*sin(2*_Clock+id.x*.1));
        float2 q = grid-id-.5;
        float shaft = Box(q-float2(0,h*.5),float2(.395,h*.5));
        c = lerp(c,Steel*(.03+.21*GlowAt(q.x+.14,8)),Edge(shaft));
        q.y = (q.y-h)*1.29;
        float r = length(q);
        float3 metal = lerp(Steel*.098,Brass,f.y)*(.23+.84*f.x*f.y);
        float glint = GlowAt(length(q-float2(-.16,.14)),7);
        c = lerp(c,metal*(1-.94*r)+glint*(.13+.56*f.y),Edge(r-.45));
    }
    return Print(c);
}

float4 FragIronDust(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float2 z = p*59;
    float2 id = floor(z);
    float2 center = clamp(Anchor(),float2(-.4,-.065),float2(.4,.065));
    float2 q = (id+.5)/59-center;
    float2 pole = Turn(float2(.39,0),_Clock*.69);
    float2 a = q-pole, b = q+pole;
    float2 field = a/pow(.015+dot(a,a),1.5)-b/pow(.015+dot(b,b),1.5);
    float seed = RandAt(id);
    float2 v = Turn(frac(z)-.5,-atan2(field.y,field.x+1e-6)+.23*(seed-.5));
    float dust = Edge(Box(v,float2(.43,.104)));
    float3 c = lerp(float3(.89,.8,.58),Coal+.23*Steel*f.x,f.y);
    float3 ink = lerp(Coal,Steel*(.29+f.x*2),f.y);
    c = lerp(c,ink,dust);
    c = lerp(c,float3(.93,.044,.014),Edge(length(p-center-pole)-.058));
    c = lerp(c,float3(.012,.17,.95),Edge(length(p-center+pole)-.058));
    return Print(c);
}

float4 FragCradle(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float3 c = lerp(float3(.012,.027,.055),float3(.075,.21,.29),.5+p.y);
    c = lerp(c,Steel*(.03+f.x*f.x),f.y);
    float swing = sin(_Clock*3.6);
    for(int i=-2;i<=2;i++)
    {
        float2 pivot = float2(i*.176,.384);
        float theta = i==-2 ? min(0,swing) : i==2 ? max(0,swing) : 0;
        float2 arm = Turn(float2(0,-.606),theta*.77);
        float2 q = p-pivot-arm;
        float2 v = Turn(p-pivot,-theta*.77);
        float wire = Box(v+float2(0,.303),float2(.0016,.303));
        c = lerp(c,Steel,Edge(wire));
        float2 n = q/.088;
        float h = sqrt(saturate(1-dot(n,n)));
        float2 portrait = Portrait(Anchor()+n*(.25+.26*(1-h)));
        float3 glass = Steel*(.13+.64*smoothstep(-.18,.04,n.y));
        glass *= 1-.83*portrait.y*(1-.54*portrait.x);
        glass += .75*GlowAt(n.y+.21,11)+.78*GlowAt(length(n-float2(-.33,.47)),6);
        glass += Brass*(1-h)*.56;
        c = lerp(c,glass,Edge(length(q)-.088));
    }
    c = lerp(c,Brass,Edge(Box(p-float2(0,.394),float2(.55,.013))));
    return Print(c);
}

float4 FragFoundry(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float level = -.18+.16*sin(_Clock*1.72)+.012*sin(24*p.x+_Clock*4);
    float d = p.y-level;
    float2 z = p*float2(12,21)+float2(_Clock,.3*_Clock);
    float slag = sin(z.x+sin(2*z.y))+sin(z.y+cos(2*z.x));
    float3 lava = lerp(float3(.41,.012,.001),float3(1,.79,.11),smoothstep(-1,1.4,slag));
    float3 c = lerp(Coal,float3(.43,.054,.006),GlowAt(d,6));
    c = lerp(c,lava,Edge(d));
    float heat = GlowAt(d,8)+.6*GlowAt(DistAt(p),97);
    float3 iron = float3(.22,.13,.1)*f.x*f.x+float3(1,.19,.013)*heat;
    c = lerp(c,iron,f.y);
    c += float3(1,.65,.27)*GlowAt(d,174);
    for(int i=0;i<3;i++)
    {
        float2 g = p*float2(26,8)-float2(.8,3+i)*_Clock;
        float seed = RandAt(floor(g));
        float2 offset = .75*(float2(seed,RandAt(floor(g)+13))-.5);
        float spark = 1-smoothstep(.042,.11,length((frac(g)-.5-offset)*float2(.95,1.52)));
        c += float3(1,.46,.035)*spark*step(.56,RandAt(floor(g)+67))*smoothstep(0,.05,d);
    }
    return Print(c);
}

float3 Chain(float3 c,float2 q,float phase)
{
    float2 v = float2(Saw(q.x/.156+phase)*.156,q.y);
    float link = length(float2(max(abs(v.x)-.04,0),v.y));
    float joiner = Box(float2(abs(v.x)-.078,v.y),float2(.045,.012));
    c = lerp(c,Steel*(.34+.78*GlowAt(v.y-.034,104)),Edge(abs(link-.033)-.011));
    return lerp(c,Brass*(.6+.39*GlowAt(v.y,128)),Edge(joiner));
}

float4 FragChainDrive(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float3 c = float3(.81,.34,.014)*(.09+.91*Stripe((p.x-p.y)*7,.55));
    float h = .31+.06*sin(_Clock*2);
    for(int i=-1;i<=1;i+=2)
    {
        float2 q = Turn(p-float2(0,h*i),.31*i);
        c = Chain(c,q,i*_Clock*2);
    }
    c = lerp(c,Coal+Steel*f.x*f.x,f.y);
    float2 belt = Turn(p-float2(0,-.34),-.12);
    return Print(Chain(c,belt,-_Clock*2.6));
}

float4 FragWindTunnel(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float d = DistAt(p);
    float2 q = p-Anchor();
    // Bend upstream tracks using the matte ahead of the current pixel.
    float ahead = DistAt(p+float2(.11,0));
    float bend = exp2(-max(0,min(d,ahead))*9);
    float lane = p.y-.155*bend*(q.y+.31)+.011*sin(12*p.x-_Clock*4);
    float phase = lane*27;
    float flow = Stripe(phase,.114);
    float pulse = GlowAt(Saw(p.x*1.45-_Clock*1.76+.07*floor(phase+.5)),8);
    float3 tint = lerp(float3(.013,.41,.96),float3(.97,.92,.16),bend);
    float3 c = float3(.004,.022,.068)+tint*flow*(.19+pulse)+.08*bend;
    c = lerp(c,Steel*(.065+f.x*f.x),f.y);
    return Print(c+float3(.14,.86,.91)*GlowAt(d,205));
}
