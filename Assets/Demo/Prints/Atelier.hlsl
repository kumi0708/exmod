sampler2D _Distance;

float GrainAt(float2 p)
{
    float3 q = frac(p.xyx*float3(.1031,.103,.0973));
    q += dot(q,q.yzx+33.33);
    return frac((q.x+q.y)*q.z);
}

float Halo(float d,float k) { return exp2(-abs(d)*k); }
float Margin(float2 p) { return tex2D(_Distance,Source(p)).r/_Crop.z; }

float4 FragGrandDrape(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float2 q = p-float2(.55*Anchor().x,0);
    float y = .5-p.y;
    float cone = smoothstep(-.08,.08,.09+.46*y-abs(q.x+.22*sin(_Clock)*y));
    float3 c = float3(.024,.009,.032)+float3(.34,.24,.105)*cone*(1-y*.7);
    c = lerp(c,float3(1,.66,.32)*(.09+cone*.45+f.x)*f.x,f.y);
    float x = abs(q.x);
    float opening = .27+.34*sin(y*2.32)+.096*sin(1.6*_Clock);
    float hem = min(opening-x,.41-p.y+.034*cos(x*14));
    float fold = .5+.5*cos((x-opening)*58+sin(x*26)+y*2);
    float3 velvet = float3(.64,.006,.037)*(.048+fold*fold)*(.55+.45*y);
    float3 gold = float3(1,.55,.1);
    velvet += gold*(.36+fold)*Edge(abs(hem+.022)-.006);
    c = lerp(c,velvet,Edge(hem));
    float bulbs = length(float2(Saw(p.x*12)/12,p.y+.47));
    return Print(c+gold*(Edge(bulbs-.013)+Halo(bulbs,59)));
}

float4 FragMoonwalk(float2 p : TEXCOORD0) : SV_Target
{
    float2 q = p-clamp(Anchor(),float2(-.42,-.1),float2(.42,.11));
    float2 z = q*float2(.94,1.08);
    float r = length(z);
    float2 f = Portrait(p+q*(r*r*2+.32));
    float2 sky = p+float2(_Clock*.025,0);
    float3 c = float3(.002,.004,.018)+Edge(length(Tile(sky*43))-.051)*step(.8,GrainAt(floor(sky*43)));
    float earth = length(p-float2(.5,-1.14))-.91;
    float clouds = sin(p.x*43+sin(p.y*60)+_Clock)+sin(p.y*71);
    c += float3(.06,.33,.86)*Edge(earth)*(.51+.19*clouds)+float3(.4,.8,1)*Halo(earth,93);
    float shell = min(r-.347,Box(float2(abs(q.x)-.329,q.y),float2(.066,.102)));
    float3 suit = float3(.76,.8,.87)*saturate(.67+q.y-q.x);
    suit *= 1-.72*Stripe(q.y*39,.42)*step(.335,abs(q.x));
    c = lerp(c,suit,Edge(min(shell,Box(q+float2(0,.51),float2(.25,.25)))));
    c = lerp(c,float3(.018,.026,.04),Edge(r-.303));
    float3 visor = lerp(float3(.11,.027,.006),float3(1,.52,.125)*f.x,f.y);
    visor += float3(.85,.45,.1)*smoothstep(.18,.3,r);
    visor += Halo(r-.236,160)*smoothstep(.09,.23,q.y-q.x);
    visor += .24*Halo(q.y+.04+.15*sin(_Clock+q.x*4),55);
    return Print(lerp(c,visor,Edge(r-.278)));
}

// A grain travels with the wind. Trace it back to the matte before
// deciding whether it belongs to the disintegrating edge.
float4 FragSirocco(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float front = p.x-Anchor().x+.066*sin(13*p.y+_Clock)-.17*sin(1.9*_Clock);
    float3 c = lerp(float3(1,.64,.22),float3(.93,.19,.045),p.y+.5);
    c += .44*Edge(length(p-float2(-.52,.18))-.145);
    float3 dust = float3(.055,.012,.014)+float3(.64,.23,.058)*f.x*f.x;
    c = lerp(c,dust,f.y*(1-smoothstep(-.09,.08,front)));
    for(int i=0;i<4;i++)
    {
        float scale = 95+i*36;
        float drift = .29+i*.07;
        float2 g = (p-_Clock*float2(drift,0))*scale;
        float seed = GrainAt(floor(g));
        float age = frac(_Clock*.49+seed);
        float2 src = p-float2(age*drift,.09*age*sin(seed*77+p.x*7+_Clock));
        float2 s = Portrait(src);
        float radius = .49*(1-age);
        float grain = Edge(length(Tile(g-.5))-radius);
        float3 ink = lerp(float3(.034,.006,.002),float3(1,.84,.36),s.x*s.x);
        c = lerp(c,ink,s.y*grain*smoothstep(-.14,.025,front));
    }
    return Print(c);
}

float4 FragMedusa(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float3 c = float3(.004,.01,.06)+float3(.01,.22,.32)*(.5+p.y);
    c = lerp(c,float3(.29,.095,.49)*(.19+f.x*f.x),f.y);
    c += float3(.12,.39,.46)*Halo(Margin(p),110);
    for(int i=0;i<5;i++)
    {
        float t = _Clock*2+i*6.7;
        float2 q = p-float2((i-2)*.37+.075*sin(t*.37),.12+.2*sin(i*4+.54*_Clock));
        q *= 1+.4*(i%3);
        q.x *= 1+.13*cos(t);
        float r = length(q*float2(1,1.35));
        float lip = q.y+.023+.009*cos(q.x*122+t);
        float3 tint = lerp(float3(.02,.77,1),float3(1,.17,.53),.5+.5*sin(i*8));
        float dome = max(r-.134,-lip);
        float ribs = Halo(Saw(atan2(q.x,q.y+.05)*2.7),10);
        float strand = q.x+.024*sin(t+q.y*19)+.02*sin(q.y*34+t*.53);
        float tail = Halo(Saw(strand*39),9)*saturate(1+q.y*2.7);
        tail *= Edge(abs(strand)-.104)*Edge(lip);
        c += tint*(Halo(dome,132)+Edge(dome)*(.18+.34*ribs)+tail);
    }
    return Print(c);
}

float4 FragCitrus(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float3 c = float3(.008,.26,.19)*(.8+.2*sin(19*p.y+_Clock));
    for(int i=0;i<2;i++)
    {
        float2 z = Turn(p,.34-i*.6)*(2.6+i*1.7)+float2(i*.3,_Clock*.15);
        float seed = GrainAt(floor(z));
        float2 q = Turn(frac(z)-.5,_Clock*(seed-.5));
        float r = length(q);
        float phase = atan2(q.y,q.x+1e-6)*10/Tau;
        float3 juice = lerp(float3(1,.08,.018),float3(.77,.92,.024),seed);
        float3 pulp = juice*(.74+.25*GrainAt(floor(q*94)));
        float pith = min(abs(r-.35)-.02,min(abs(Saw(phase))*r-.007,r-.052));
        float3 fruit = lerp(pulp,float3(1,.92,.65),Edge(pith));
        c = lerp(c,fruit,Edge(r-.41)*step(i*.64,seed));
    }
    float3 ink = lerp(float3(.23,.008,.018),float3(1,.5,.012),f.x);
    ink += float3(.04,.54,.36)*smoothstep(.5,.82,f.x);
    c = lerp(c,ink,f.y);
    return Print(lerp(c,float3(1,.9,.61),Edge(abs(Margin(p))-.012)));
}

float4 FragBlueprint(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float2 q = p-Anchor();
    float2 grid = abs(Tile(p*10));
    float3 c = float3(.004,.043,.26)+.075*Edge(min(grid.x,grid.y)-.009);
    float contour = Halo(Margin(p),285);
    float detail = saturate(length(float2(ddx(f.x),ddy(f.x)))*7);
    float marks = Edge(abs(abs(q.x)-.46)-.0015)+Edge(abs(q.y)-.0015);
    float ruler = Edge(abs(q.y)-.021)*Stripe(q.x*36,.09);
    float2 v = float2(abs(q.x)-.46,q.y);
    float arrow = Edge(abs(v.y)+abs(v.x+.027)*.4-.015);
    float scan = Halo(p.y-Saw(_Clock*.38),43);
    float3 pen = float3(.46,.9,1);
    c += pen*(contour+(detail+.11)*f.y+.44*marks+ruler+arrow);
    c += float3(.1,.59,.92)*scan*(.42+f.y);
    return Print(c);
}

float4 FragMarbling(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float2 z = (p-Anchor())*4;
    // Alternating shear keeps the coloured veins continuous through folds.
    for(int i=0;i<6;i++)
    {
        z.x += .69*sin(z.y+.5*_Clock+i*.9);
        z.y += .53*cos(z.x-_Clock*.38+i*1.7);
        z = Turn(z,.74)*1.18;
    }
    float phase = z.x*.36+z.y*.18+.07*_Clock+.46*f.x*f.y;
    float3 ink = lerp(float3(.02,.06,.09),float3(.035,.43,.34),smoothstep(.2,.67,frac(phase)));
    ink = lerp(ink,float3(.97,.72,.49),Stripe(phase,.23));
    ink = lerp(ink,float3(.83,.084,.034),Stripe(phase+.22,.11));
    float3 milk = float3(1,.78,.53)*(.13+f.x*f.x);
    return Print(lerp(ink,ink*(.2+f.x*.6)+milk*.76,f.y));
}

float4 FragManeki(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float2 q = p-Anchor()-float2(0,.064);
    q.x = abs(q.x);
    float3 red = float3(.86,.026,.016);
    float3 cream = float3(1,.83,.56);
    float3 c = red*(.58+.32*Stripe(length(float2(Saw(p.x*4),Saw(p.y*4)))*4,.17));
    float2 ear = Turn(q-float2(.226,.205),-.31-.13*sin(_Clock*4));
    float d = max(abs(ear.x)+ear.y*.58-.115,-ear.y-.09);
    c = lerp(c,cream*(.13+1.23*f.x*f.x),f.y);
    c = lerp(c,cream,Edge(d));
    c = lerp(c,red,Edge(d+.03));
    float muzzle = length(q-float2(.042,-.086));
    c = lerp(c,cream,Edge(muzzle-.055));
    float whisker = 1;
    for(int i=-1;i<=1;i++)
        whisker = min(whisker,abs(q.y+.079-i*(.016+.22*q.x)-.014*sin(_Clock*3+q.x*9)));
    float stripe = max(whisker-.004,abs(q.x-.19)-.114);
    c = lerp(c,float3(.018,.006,.005),Edge(stripe));
    c = lerp(c,red,Edge(length(float2(q.x,q.y+.053)*float2(.73,1))-.02));
    float2 bell = q-float2(0,-.24+.012*sin(4*_Clock));
    c = lerp(c,red,Edge(abs(bell.y-.045-.59*q.x*q.x)-.019)*f.y);
    float3 gold = float3(1,.56,.025)*(.72+.32*sin(bell.y*63));
    c = lerp(c,gold,Edge(length(bell)-.061));
    return Print(c*(1-.93*Edge(min(length(bell)-.014,max(bell.x-.004,abs(bell.y+.031)-.031)))));
}
