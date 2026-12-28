sampler2D _Distance;
static const float3 Rice = float3(1,.85,.59);
static const float3 Sumi = float3(.008,.012,.027);
static const float3 Beni = float3(.79,.019,.025);
static const float3 Indigo = float3(.009,.063,.21);

float Seed(float2 p)
{
    float3 q = frac(p.xyx*float3(.1031,.103,.0973));
    q += dot(q,q.yzx+33.33);
    return frac((q.x+q.y)*q.z);
}

float Shine(float d, float k) { return exp2(-abs(d)*k); }
float Rim(float2 p) { return tex2D(_Distance,Source(p)).r/_Crop.z; }

float4 FragHanabi(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float3 sky = float3(.012,.008,.052);
    for(int i=0;i<6;i++)
    {
        float t = _Clock*.48+i*.17;
        float age = frac(t);
        float2 id = float2(i,floor(t));
        float2 q = p-float2((i%2==0 ? 1 : -1)*(.2+.43*Seed(id)),.33*Seed(id+8)-.04);
        q.y += age*age*.22;
        float3 tint = .52+.48*cos(i*2.4+float3(0,2,4));
        float r = length(q);
        float a = atan2(q.y,q.x+1e-6)*48/Tau;
        float speed = .25+.24*Seed(float2(floor(a+.5),i));
        float shell = speed*(1-exp2(-4*age));
        float tail = Shine(max(0,shell-r),35)*Shine(max(0,r-shell),310);
        float spark = Shine(Saw(a)*r,109)*tail;
        sky += tint*(spark*3+Shine(r-shell,65)*.16+Shine(r,10)*.23)*(1-age);
    }
    float3 ink = float3(.16,.08,.35)*f.x*f.x;
    return Print(lerp(sky,ink,f.y)+float3(1,.49,.15)*Shine(Rim(p),154));
}

float4 FragKoinobori(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float3 c = lerp(float3(.56,.84,.94),float3(.065,.48,.78),.5+p.y);
    c += .48*Edge(length(p-float2(-.46,.19))-.18);
    c = lerp(c,Indigo+Rice*f.x*f.x,f.y);
    for(int i=0;i<4;i++)
    {
        float2 q = p-float2(i%2==0 ? -.31 : .31,.33-i*.22);
        q.x *= i%2==0 ? -1 : 1;
        q.y += .045*sin(_Clock*3+i*2-11*q.x)*(.5+q.x);
        float x = q.x, y = abs(q.y);
        float3 dye = i==0 ? Sumi : i==1 ? Beni : i==2 ? Indigo : float3(.01,.36,.21);
        float shape = max(max(-x,x-.405-y*1.6),y-.083+.06*x);
        float scales = length(float2(Saw(x*15+.5*floor(q.y*21)),Saw(q.y*21-.5)));
        float3 fish = lerp(dye,Rice,.8*Edge(abs(scales-.39)-.056)*step(.155,x));
        fish = lerp(fish,Rice,Edge(min(abs(x-.14)-.009,x-.018)));
        float eye = length(q-float2(.073,.015));
        fish = lerp(fish,Rice,Edge(eye-.042));
        fish = lerp(fish,Sumi,Edge(eye-.025));
        fish += Edge(length(q-float2(.065,.025))-.008);
        c = lerp(c,fish*(1-4*y),Edge(shape));
    }
    return Print(c);
}

float4 FragDaruma(float2 p : TEXCOORD0) : SV_Target
{
    float2 center = float2(clamp(Anchor().x,-.34,.34),0);
    float2 q = Turn(p-center,.13*sin(2.6*_Clock));
    float2 u = q-float2(0,.094);
    float2 f = Portrait(Anchor()+u*1.15+float2(0,.055));
    float3 gold = float3(.99,.53,.068);
    float3 c = gold*(.68+.32*Stripe((p.x+p.y)*11,.13));
    float r = length(q*float2(1+.32*q.y,.91));
    float3 lacquer = Beni*(.38+.72*saturate(1-r+q.y-q.x));
    float2 v = float2(abs(q.x),q.y);
    float curl = length((v-float2(.32,-.19))*float2(1.6,.8));
    lacquer = lerp(lacquer,gold,Edge(abs(curl-.109)-.008));
    float badge = length((q+float2(0,.285))*float2(.76,1));
    lacquer = lerp(lacquer,gold,Edge(badge-.097));
    float crest = min(abs(badge-.073),abs(badge-.042));
    lacquer = lerp(lacquer,Beni,Edge(crest-.009));
    c = lerp(c,lacquer,Edge(r-.428));
    float face = length(u*float2(.85,1.12));
    c = lerp(c,Sumi,Edge(face-.268));
    c = lerp(c,lerp(Rice,Sumi,f.y*saturate(1.03-1.32*f.x)),Edge(face-.253));
    float brow = abs(u.y-.157+.87*(v.x-.125)*(v.x-.125)*4);
    c = lerp(c,Sumi,Edge(max(brow-.018,abs(v.x-.135)-.099)));
    return Print(c);
}

// Paint each overlapping row from its crest down, so lower arcs hide
// the bases of those above them like a traditional seigaiha pattern.
float4 FragSeigaiha(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float2 z = p*4.3;
    float3 c = Rice;
    for(int i=0;i<4;i++)
    {
        float row = floor(z.y)+1-i;
        float x = Saw(z.x+row*.5+.13*sin(_Clock*1.4+row));
        float r = length(float2(x,(z.y-row)*.48));
        float3 dye = lerp(Indigo,float3(.014,.39,.42),.5+.45*sin(row*12));
        float3 arc = lerp(dye,Rice,Stripe(r*7,.18));
        c = lerp(c,arc,Edge(r-.727));
    }
    float3 fg = lerp(Sumi,Beni,smoothstep(.19,.48,f.x));
    fg = lerp(fg,Rice,smoothstep(.53,.66,f.x));
    return Print(lerp(c,fg,f.y)+Rice*Shine(Rim(p),158));
}

float4 FragChochin(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float3 c = Sumi;
    for(int i=0;i<2;i++)
    {
        float2 z = p*float2(4+i,2.6+i)+float2(.5*i,.24*i);
        float2 id = floor(z);
        float seed = Seed(id);
        float2 q = frac(z)-.5;
        q.x += .096*sin(_Clock*1.7+seed*12)*(1-q.y);
        float r = length(q*float2(1,.87));
        float3 tint = lerp(float3(1,.083,.006),float3(1,.58,.142),step(.74,seed));
        float3 paper = tint*(1.38-2.6*r)*(.71+.29*Stripe(q.y*21,.68));
        float d = Box(float2(q.x,abs(q.y)-.355),float2(.179,.053));
        float weight = i==0 ? .34 : step(.34,seed);
        c = lerp(c,Sumi,weight*Edge(abs(q.x)-.008));
        c = lerp(c,paper,weight*Edge(r-.326));
        c = lerp(c,Sumi,weight*Edge(d));
        c += weight*tint*Shine(r,6)*.36*(1-smoothstep(.32,.43,r));
    }
    float3 face = float3(1,.3,.058)*f.x*f.x+Sumi;
    return Print(lerp(c,face,f.y)+float3(.96,.33,.065)*Shine(Rim(p),95));
}

float Fold(float2 p, float2 a, float2 b, float2 c)
{
    float2 ab = Perp(b-a), bc = Perp(c-b), ca = Perp(a-c);
    float s = sign(dot(ab,c-a));
    // The two wings wind in opposite directions. Orient each half-plane
    // before intersecting them so an outside pixel fails any one edge.
    return Edge(-min(s*dot(ab,p-a),min(s*dot(bc,p-b),s*dot(ca,p-c))));
}

float4 FragOrizuru(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float3 c = lerp(float3(.18,.036,.14),float3(.95,.56,.34),.5+p.y);
    c = lerp(c,Sumi+float3(.55,.12,.088)*f.x*f.x,f.y);
    for(int i=0;i<7;i++)
    {
        float t = _Clock*.085+i*.147;
        float2 q = p-float2(Saw(t)*2.25,.33*sin(i*4.7+t*4));
        q = Turn(q,-.17)*(3.6+(i%3)*1.3);
        float h = .49+.31*sin(t*49);
        float2 a = float2(-.24,0), b = float2(.21,-.04);
        float3 paper = i%3==0 ? float3(1,.17,.03) : Rice;
        c = lerp(c,paper*.52,Fold(q,a,b,float2(-.63,h)));
        c = lerp(c,paper,Fold(q,a,b,float2(.43,.47)));
        c = lerp(c,paper*.8,Fold(q,float2(.31,.31),float2(.43,.47),float2(.61,.27)));
        c = lerp(c,paper*.54,Fold(q,float2(-.69,.22),b,float2(-.07,-.16)));
        c = lerp(c,paper,Fold(q,a,b,float2(-.26,-h)));
        c = lerp(c,paper*.74,Fold(q,float2(.01,0),b,float2(-.26,-h)));
    }
    return Print(c);
}

float4 FragShoji(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float light = length(p-float2(.39*sin(.84*_Clock),.12));
    float3 paper = lerp(float3(.98,.55,.19),float3(.33,.064,.046),saturate(light));
    paper += .46*Edge(light-.225);
    float shadow = 1-smoothstep(-.012,.012,Rim(p));
    float3 c = lerp(paper,Sumi+.08*paper*f.x,shadow);
    float2 grid = abs(Tile((p+float2(.039*sin(_Clock),0))*float2(4.8,7)));
    float wood = min(grid.x-.021,grid.y-.026);
    float frame = abs(abs(p.x)-.7-.05*cos(_Clock))-.019;
    c *= .9+.15*Seed(floor(p/Pixel));
    return Print(lerp(c,float3(.039,.01,.007),Edge(min(wood,frame))));
}

float4 FragHanaikada(float2 p : TEXCOORD0) : SV_Target
{
    float water = -.145+.048*sin(_Clock*.94);
    float y = p.y-water;
    float wave = sin(173*y+_Clock*3+sin(17*p.x))+sin(87*y+_Clock);
    float2 q = float2(p.x+(y<0 ? .029*wave : 0),water+abs(y));
    float2 f = Portrait(q);
    float3 c = lerp(float3(.99,.44,.51),float3(.32,.12,.38),q.y+.5);
    c = lerp(c,float3(.065,.018,.1)+float3(.88,.44,.49)*f.x*f.x,f.y);
    c = lerp(c,c*float3(.37,.59,.86)+.063*(1+wave*.5),Edge(y));
    c += Rice*Shine(y,160);
    for(int i=0;i<3;i++)
    {
        float2 z = p*(5+3*i)+_Clock*float2(-.39-i*.12,.28+i*.045);
        float seed = Seed(floor(z));
        float2 jitter = .52*(float2(Seed(floor(z)+9),Seed(floor(z)+67))-.5);
        float2 v = Turn(frac(z)-.5-jitter,seed*Tau+_Clock);
        float petal = length(v*float2(1.6,1))-.144+.048*Shine(v.x,66)*step(0,v.y);
        float3 pink = lerp(float3(1,.21,.42),float3(1,.94,.87),seed);
        c = lerp(c,pink,Edge(petal)*step(.5,seed));
    }
    return Print(c);
}
