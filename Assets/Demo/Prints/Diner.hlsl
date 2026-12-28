float _EyeSpan;

// Fit roughly four eye spacings across a circular frame on close-ups.
float2 Inset(float2 p, float radius)
{
    float scale = clamp(_EyeSpan*Aspect*2/(_Crop.z*radius),1, .49/radius);
    float2 limit = min(.5,scale*radius/float2(Aspect,1)*_Crop.zw);
    float2 center = clamp(_Focus,limit,1-limit);
    return Portrait((center-_Crop.xy)*float2(Aspect,1)/_Crop.zw+p*scale);
}
static const float3 Milk = float3(1,.925,.75);
static const float3 Cocoa = float3(.064,.018,.008);
static const float3 Cherry = float3(.85,.018,.034);
static const float3 Mint = float3(.044,.65,.53);
static const float3 Butter = float3(1,.49,.018);

float Crumb(float2 p)
{
    float3 q = frac(p.xyx*float3(.1031,.103,.0973));
    q += dot(q,q.yzx+33.33);
    return frac((q.x+q.y)*q.z);
}

float Glaze(float x,float k) { return exp2(-abs(x)*k); }
float3 Gingham(float2 p,float3 dye)
{
    return lerp(Milk,dye,.5*(Stripe(p.x*7,.5)+Stripe(p.y*7,.5)));
}

float4 FragSunnySide(float2 p : TEXCOORD0) : SV_Target
{
    float2 z = p-float2(.45*Anchor().x,0);
    float3 c = Gingham(p,Cherry);
    float handle = length(float2(max(abs(z.x-.59)-.18,0),z.y));
    float pan = min(length(z)-.48,handle-.062);
    c = lerp(c,float3(.028,.024,.032)+.23*Glaze(pan,123),Edge(pan));
    float2 q = z-.034*sin(float2(1.7,2.5)*_Clock);
    float a = atan2(q.y,q.x+1e-6);
    float white = length(q)-.36-.037*sin(5*a)-.027*cos(3*a+_Clock)-.008*sin(17*a);
    c = lerp(c,Milk*(1-.49*Glaze(white,66)),Edge(white));
    float2 u = q*float2(1+.037*sin(_Clock*6),1);
    float2 f = Inset(u,.21);
    float3 yolk = lerp(Butter,float3(.24,.035,.001),f.y*saturate(1.24-1.55*f.x));
    yolk *= 1-.52*smoothstep(.156,.213,length(u));
    yolk += .68*Glaze(length((u-float2(-.093,.107))*float2(1,1.6)),53);
    return Print(lerp(c,yolk,Edge(length(u)-.21)));
}

float4 FragLatteArt(float2 p : TEXCOORD0) : SV_Target
{
    float2 q = Turn(p,-.28);
    float r = length(q);
    float grain = Crumb(floor(p/Pixel));
    float3 c = Mint*.18*(.82+.18*grain);
    c = lerp(c,Milk*.78,Edge(r-.481));
    c *= 1-.52*Glaze(r-.398,55);
    float handle = abs(length((q-float2(.432,0))*float2(.82,1))-.092)-.028;
    c = lerp(c,Milk,Edge(min(handle,r-.397)));
    float2 z = Turn(p,.093*sin(_Clock));
    float a = atan2(z.y,z.x+1e-6);
    float2 f = Inset(z+.006*sin(z.yx*37+_Clock),.36);
    float foam = smoothstep(.16,.72,f.x)*f.y;
    float leaves = Stripe(18*a/Tau+.47*sin(r*61-_Clock*2),.52);
    foam = lerp(foam,leaves*.88,smoothstep(.25,.32,r));
    float3 coffee = lerp(Cocoa,float3(.51,.205,.047),.34+Glaze(r-.346,38));
    coffee = lerp(coffee,Milk,saturate(foam+.085*f.y))*(.91+.1*grain);
    coffee += .27*Glaze(r-.352,337);
    return Print(lerp(c,coffee,Edge(r-.364)));
}

float4 FragPopcorn(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(Anchor()+p*1.05);
    float3 c = lerp(float3(.12,.004,.018),float3(.98,.156,.021),saturate(.83-length(p)));
    c = lerp(c,Milk*(.13+f.x*f.x),f.y);
    // A kernel follows a ballistic arc from the carton, then drops behind it.
    for(int i=0;i<28;i++)
    {
        float t = _Clock*.68+i*.618;
        float age = frac(t);
        float2 id = float2(i,floor(t));
        float h = (.5+.53*Crumb(id))*4*age*(1-age);
        float x = (.09+age*.86)*(.34+.72*Crumb(id+5))*(i%2==0 ? 1 : -1);
        float2 q = Turn(p-float2(x,h-.39),t*6);
        float d = min(length(q+float2(.018,0)),length(q-float2(.019,.005)));
        d = min(d,length(q-float2(.003,.023)))-.026;
        float3 corn = lerp(Milk,Butter,.73*Glaze(length(q),67)+.25*Glaze(d,150));
        c = lerp(c,corn,Edge(d));
    }
    float box = max(abs(p.x)-.32-.24*(p.y+.29),p.y+.29);
    float3 stripes = lerp(Cherry,Milk,Stripe(p.x*12/(1+.63*(p.y+.29)),.51));
    return Print(lerp(c,stripes+Glaze(p.y+.3,88),Edge(box)));
}

float4 FragHoneycomb(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Portrait(p);
    float2 z = p*6.5;
    float2 pitch = float2(1,1.73205);
    float2 a = Tile(z/pitch)*pitch, b = Tile(z/pitch+.5)*pitch;
    float2 q = dot(a,a)<dot(b,b) ? a : b;
    float hex = max(abs(q.x),dot(abs(q),float2(.5,.866025)));
    float seed = Crumb(floor((z-q)*4+.5));
    float3 c = lerp(float3(.52,.107,.003),Butter,seed)+.46*Glaze(hex-.462,46);
    c = lerp(c,Cocoa+Butter*f.x*f.x,f.y);
    for(int i=0;i<5;i++)
    {
        float t = _Clock*1.22+i*2.513;
        float2 v = p-float2(.66*cos(t),.32*sin(t*2+i));
        v = Turn(v,.42*sin(t*3));
        float2 wing = float2(abs(v.x)-.024,v.y-.043-.012*sin(24*t));
        c = lerp(c,Milk,.86*Edge(length(wing*float2(1.2,.79))-.033));
        float body = length(v*float2(.72,1))-.042;
        float3 bee = lerp(Cocoa,Butter,Stripe(v.x*32,.51));
        c = lerp(c,bee,Edge(body));
        c = lerp(c,Cocoa,Edge(length(v-float2(.047*sign(sin(t)),.006))-.023));
    }
    return Print(c);
}

float4 FragSodaPop(float2 p : TEXCOORD0) : SV_Target
{
    float wave = .303+.025*sin(9*p.x+_Clock*3)+.014*sin(16*p.x-_Clock*4);
    float2 f = Portrait(p+float2(.009*sin(p.y*38+_Clock*3),0));
    float3 c = lerp(float3(.013,.18,.39),float3(.06,.97,.73),p.y+.5);
    c = lerp(c,Milk,Edge(wave-p.y));
    c = lerp(c,float3(.004,.078,.18)+float3(.27,.98,.92)*f.x*f.x,f.y);
    float2 straw = Turn(p-float2(.494,.29),-.34);
    float3 candy = lerp(Cherry,Milk,Stripe((straw.y-straw.x)*9,.5));
    c = lerp(c,candy,Edge(Box(straw,float2(.041,.56)))*(.39+.61*step(wave,p.y)));
    for(int i=0;i<3;i++)
    {
        float2 g = p*(5+i*5)-float2(0,_Clock*(1.19+i*.77));
        float2 id = floor(g);
        float seed = Crumb(id);
        float2 q = frac(g)-.5-.34*(float2(seed,Crumb(id+9))-.5);
        float radius = .08+.215*seed;
        float ring = length(q)-radius;
        float shine = Glaze(length(q+radius*float2(.38,-.47)),28);
        float bubble = .62*Glaze(ring,36)+shine;
        c += bubble*(1-.78*f.y)*step(.65,seed)*smoothstep(0,.052,wave-p.y);
    }
    return Print(c+.37*Glaze(p.y-wave,93));
}

float4 FragSushiBar(float2 p : TEXCOORD0) : SV_Target
{
    float2 f = Inset(p,.255);
    float3 c = lerp(float3(.01,.087,.19),float3(.025,.36,.39),.5+p.y);
    c = lerp(c,Milk*(.13+f.x*f.x),f.y);
    for(int i=0;i<2;i++)
    {
        float x = p.x*2.52+(i==0 ? 1 : -1)*_Clock*.49;
        float2 q = float2(Saw(x)/2.52,p.y-(i==0 ? -.325 : .37));
        float3 plate = lerp(Cherry,Butter,step(.5,Crumb(floor(x+.5))));
        float belt = abs(q.y+.078)-.053;
        c = lerp(c,Cocoa+.055*Stripe(18*x,.78),Edge(belt));
        c = lerp(c,plate,Edge(length(float2(q.x,(q.y+.058)*4.2))-.179));
        float rice = length(max(abs(q)-float2(.072,.014),0))-.036;
        float3 white = Milk*(.8+.2*Crumb(floor(p/Pixel)));
        c = lerp(c,white,Edge(rice));
        float fish = length(max(abs(q-float2(0,.047))-float2(.099,.006),0))-.026;
        float3 salmon = lerp(float3(1,.124,.046),Milk,Stripe((q.x-q.y)*19,.19));
        float3 egg = lerp(Butter,Cocoa,Edge(abs(q.x)-.025));
        c = lerp(c,i==0 ? salmon : egg,Edge(fish));
    }
    return Print(c);
}

float4 FragGelato(float2 p : TEXCOORD0) : SV_Target
{
    float2 q = p-float2(.48*Anchor().x+.038*sin(_Clock*2),0);
    float3 c = lerp(float3(.93,.26,.49),Milk,.5+p.y);
    float cone = max(abs(q.x)-.45*(q.y+.49),q.y+.026);
    float waffle = min(abs(Saw((q.x+q.y)*17)),abs(Saw((q.x-q.y)*17)));
    c = lerp(c,lerp(float3(.45,.14,.029),float3(.92,.49,.16),Edge(waffle-.095)),Edge(cone));
    for(int i=0;i<2;i++)
    {
        float2 v = q-float2(i==0 ? -.117 : .117,.039);
        float3 scoop = i==0 ? Mint : float3(.97,.16,.29);
        c = lerp(c,scoop*(.85+v.y-v.x),Edge(length(v)-.146));
    }
    float2 u = q-float2(0,.217+.012*cos(3*_Clock));
    float2 f = Inset(u,.182);
    float rim = length(u)-.182;
    float3 vanilla = lerp(Milk,Cocoa,f.y*saturate(1.14-1.12*f.x));
    c = lerp(c,vanilla*(.84+u.y-.67*u.x),Edge(rim));
    float2 cherry = u-float2(.037,.194);
    c = lerp(c,Cocoa,Edge(Box(Turn(cherry,.44),float2(.005,.082))));
    return Print(lerp(c,Cherry+Glaze(length(cherry+float2(.014,-.016)),98),Edge(length(cherry)-.048)));
}

float4 FragPizzaSpin(float2 p : TEXCOORD0) : SV_Target
{
    float2 center = float2(.26*Anchor().x,0);
    float2 q = Turn(p-center,_Clock*.47);
    float a = atan2(q.y,q.x+1e-6)*8/Tau;
    float wedge = floor(a+.5);
    float3 c = Gingham(p,float3(.083,.48,.16));
    // Pull each slice out along its own radial axis.
    float2 v = Turn(q,-wedge*Tau/8);
    v.x -= .025+.073*pow(.5+.5*sin(_Clock*2+wedge*Tau/8),4);
    float edge = max(length(v)-.404,abs(v.y)-v.x*.414214);
    float3 cheese = lerp(float3(1,.51,.043),float3(.54,.15,.031),smoothstep(.33,.377,length(v)));
    float salami = min(length(v-float2(.284,.044)),length(v-float2(.168,-.017)));
    cheese = lerp(cheese,Cherry*.73,Edge(salami-.049));
    cheese += .15*Crumb(floor(v*247));
    c = lerp(c,cheese,Edge(edge));
    // Apply the inverse slice translation before sampling the portrait.
    float2 source = Turn(v,wedge*Tau/8-_Clock*.47);
    float2 f = Inset(source,.404);
    return Print(lerp(c,Cocoa+Milk*f.x*f.x,f.y*Edge(edge)*.84));
}
