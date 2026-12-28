static const float3 Chalk = float3(.98,.95,.82);
static const float3 Night = float3(.006,.009,.024);
static const float3 RedTeam = float3(.93,.024,.03);
static const float3 BlueTeam = float3(.025,.14,.84);
static const float3 Gold = float3(1,.54,.043);

float Flash(float d,float k) { return exp2(-abs(d)*k); }

float3 Player(float2 p,float3 bg,float3 tint)
{
    float2 f = Portrait(p);
    return lerp(bg,Night+tint*(.075+f.x*f.x),f.y);
}

float3 Ball(float3 c,float2 q,float3 tint)
{
    float r = length(q);
    float light = saturate(.58+.44*sqrt(saturate(1-r*r))+.29*(q.y-q.x));
    return lerp(c,tint*light+.61*Flash(length(q-float2(-.34,.42)),9),Edge(r-1));
}

float4 FragRally(float2 p : TEXCOORD0) : SV_Target
{
    float2 v = abs(p);
    float court = abs(Box(p,float2(.79,.421)));
    court = min(court,abs(Box(p,float2(.46,.32))));
    court = min(court,max(v.y,v.x-.46));
    float3 c = lerp(float3(.013,.35,.19),Chalk,Edge(court-.006));
    c = Player(p,c,float3(.51,.86,1));
    float t = abs(Saw(_Clock*.51))*2;
    float2 center = float2(1.43*(t-.5),.32-2.15*(t-.5)*(t-.5));
    float net = max(v.x-.035,abs(Saw(p.y*49))-.19);
    c = lerp(c,Chalk,Edge(min(net,abs(v.x-.039)-.004)));
    float2 q = Turn((p-center)/.086,_Clock*7);
    float seam = abs(length(float2(abs(q.x)-1.12,q.y))-.76);
    return Print(Ball(c,q,lerp(float3(.68,.98,.013),Chalk,Edge(seam-.072))));
}

float4 FragTenpin(float2 p : TEXCOORD0) : SV_Target
{
    float t = frac(_Clock*.46);
    float hit = smoothstep(.43,.69,t)*(1-smoothstep(.86,1,t));
    float3 c = Player(p,lerp(Night,float3(.18,.04,.42),p.y+.5),float3(.82,.55,1));
    float wood = p.x/(.65-p.y);
    c = lerp(c,Gold*(.54+.11*Stripe(wood*7,.51)),Edge(p.y+.237));
    for(int i=-3;i<=3;i++)
    {
        float side = i<0 ? -1 : 1;
        float2 q = p-float2(i*.147+side*hit*.21,-.351+.24*sin(hit*3.14));
        q = Turn(q,side*hit*(1.6+.32*i));
        float w = .034+.037*Flash(q.y-.091,13)+.018*Flash(q.y-.293,34);
        float d = max(abs(q.x)-w,max(-q.y,q.y-.335));
        d = max(d,length(float2(q.x,max(q.y-.288,0)))-.048-.03*step(q.y,.18));
        float3 pin = lerp(Chalk,RedTeam,Edge(abs(abs(q.y-.215)-.021)-.009));
        c = lerp(c,pin*(.81-4*q.x),Edge(d));
    }
    float2 ball = Turn((p-float2(-1.17+2.4*t,-.262))/.143,t*16);
    c = Ball(c,ball,float3(.09,.055,.72));
    float holes = min(length(ball+float2(0,.22)),length(float2(abs(ball.x)-.18,ball.y-.19)));
    return Print(lerp(c,Night,Edge(holes-.097)));
}

float4 FragFastball(float2 p : TEXCOORD0) : SV_Target
{
    float2 q = Turn(p-.3*Anchor(),.44*sin(2*_Clock));
    float3 c = lerp(BlueTeam,Night,.57+.3*sin(p.y*48-_Clock*8));
    float2 f = Portrait(Anchor()+q*1.17);
    float3 hide = lerp(Chalk,float3(.07,.028,.013),f.y*(1-f.x));
    float2 v = float2(abs(q.x)-.585,q.y);
    float seam = length(v)-.355;
    float a = atan2(v.y,v.x+1e-6);
    float thread = Saw(a*7.957747+.21*sign(q.x)*sin(_Clock)+abs(seam)*6);
    float stitches = max(abs(thread)-.115,abs(seam)-.04);
    hide = lerp(hide,RedTeam,Edge(min(abs(seam)-.005,stitches)));
    return Print(lerp(c,hide*(1-.69*dot(q,q)),Edge(length(q)-.46)));
}

float4 FragCueTable(float2 p : TEXCOORD0) : SV_Target
{
    float3 c = Player(p,float3(.006,.24,.122),float3(.37,.97,.62));
    float rail = Box(p,float2(.818,.424));
    c = lerp(c,float3(.18,.051,.014),Edge(-rail));
    float pocket = length(float2(Saw(p.x/.803)*.803,abs(p.y)-.417));
    c = lerp(c,Night,Edge(pocket-.059));
    float t = frac(_Clock*.38);
    float hit = smoothstep(.3,.91,t)*(1-smoothstep(.92,1,t));
    for(int j=0;j<4;j++)
    for(int i=0;i<=j;i++)
    {
        float2 center = float2(.1+j*.093,(i-j*.5)*.109);
        center += hit*float2(.16+.068*cos(i*9+j),.098*(i-j*.5));
        float2 q = (p-center)/.053;
        float3 ink = j==1 ? BlueTeam : i%2==0 ? Gold : RedTeam;
        if(j==2 && i==1) ink=Night;
        c = Ball(c,q,lerp(ink,Chalk,Edge(length(q)-.325)));
    }
    float x = -.58+.57*smoothstep(0,.3,t)-.28*hit;
    c = Ball(c,(p-float2(x,0))/.053,Chalk);
    float cue = Box(p-float2(x-.51-.19*hit,0),float2(.44,.012));
    return Print(lerp(c,Gold,Edge(cue)));
}

float4 FragRingside(float2 p : TEXCOORD0) : SV_Target
{
    float3 c = lerp(BlueTeam,RedTeam,smoothstep(-.31,.31,p.x))*(.14+.44*p.y+.16*_Decay);
    float bulbs = length(float2(Saw(p.x*10)/10,p.y-.425));
    c += Chalk*(Edge(bulbs-.022)+Flash(bulbs,42));
    c = Player(p,c,Chalk);
    for(int i=0;i<3;i++)
    {
        float d = p.y+.39-i*.104+.028*cos(4*p.x+_Clock);
        float3 rope = i==0 ? BlueTeam : i==1 ? Chalk : RedTeam;
        c = lerp(c,rope*(.36+.67*Flash(d-.004,135)),Edge(abs(d)-.016));
    }
    for(int j=-1;j<=1;j+=2)
    {
        float punch = pow(saturate(sin(4*_Clock*j)),4);
        float2 q = Turn(p-float2(j*(.697-.24*punch),-.12+.145*punch),j*.42);
        float3 leather = j<0 ? BlueTeam : RedTeam;
        float glove = min(length(q)-.162,length(q+float2(j*.125,.086))-.073);
        c = lerp(c,leather*(.63+2*q.y)+.32*Flash(glove,83),Edge(glove));
        float cuff = Box(q+float2(0,.199),float2(.123,.061));
        c = lerp(c,lerp(leather,Chalk,Edge(abs(q.y+.198)-.022)),Edge(cuff));
    }
    return Print(c);
}

float4 FragSwish(float2 p : TEXCOORD0) : SV_Target
{
    float2 q = p-float2(.47,0);
    float3 c = Player(p,float3(.029,.062,.18),Gold);
    float board = abs(Box(q-float2(0,.155),float2(.29,.203)));
    c = lerp(c,Chalk,Edge(board-.011));
    float t = frac(_Clock*.57);
    float2 b = float2(-1.17*max(0,1-t/.68),.31-3.55*(t-.36)*(t-.36));
    float2 v = Turn((q-b)/.103,_Clock*6);
    float seam = min(min(abs(v.x),abs(v.y)),abs(length(float2(abs(v.x)-1.17,v.y))-.72));
    c = Ball(c,v,lerp(float3(1,.195,.014),Night,Edge(seam-.042)));
    float width = .168+.194*q.y+.034*Flash(q.y-b.y,19);
    float mesh = min(abs(Saw(3*q.x/width+q.y*19)),abs(Saw(3*q.x/width-q.y*19)));
    float net = max(max(abs(q.x)-width,abs(q.y+.141)-.14),mesh-.07);
    c = lerp(c,Chalk,Edge(net));
    return Print(lerp(c,RedTeam,Edge(Box(q,float2(.196,.017)))));
}

float4 FragLapPool(float2 p : TEXCOORD0) : SV_Target
{
    float2 z = p*17;
    for(int i=0;i<3;i++) z += .67*sin(z.yx+_Clock*(i+1)*.57+i);
    float light = Flash(sin(z.x)+cos(z.y),4);
    float3 c = Player(p+.009*sin(z),float3(.004,.32,.56),float3(.24,.92,1));
    c += float3(.12,.43,.49)*light;
    float2 q = float2(abs(p.x)-.51+.011*sin(21*p.y+_Clock*3),p.y);
    float n = q.y*29+_Clock*3;
    float3 floatie = frac(n/12)<.5 ? RedTeam : Chalk;
    float d = Box(float2(q.x,Saw(n)/29),float2(.042,.014));
    c = lerp(c,floatie*(.43+.68*Flash(q.x+.012,42)),Edge(d));
    return Print(c);
}

float4 FragPodium(float2 p : TEXCOORD0) : SV_Target
{
    float3 c = Night+float3(.036,.014,.09)*(.5+p.y);
    for(int i=-1;i<=1;i++)
    {
        float2 q = p-float2(.527*i,(i==0 ? .115 : -.096)+.027*sin(3*_Clock+i));
        float3 alloy = i==0 ? Gold : i<0 ? float3(.59,.71,.83) : float3(.64,.197,.058);
        float strap = abs(abs(q.x)-.031-q.y*.38);
        c = lerp(c,i<0 ? BlueTeam : RedTeam,Edge(max(strap-.053,-q.y)));
        float r = length(q);
        float2 f = Portrait(Anchor()+q*1.62);
        float gleam = Flash(q.x+.42*q.y-.24*sin(_Clock*2+i),32);
        float3 medal = alloy*(.38+.41*gleam+.5*Flash(r-.211,156));
        medal += alloy*f.y*(f.x-.26)*Edge(r-.19);
        c = lerp(c,medal,Edge(r-.232));
    }
    return Print(c);
}
