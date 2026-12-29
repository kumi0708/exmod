static const float3 Cream = float3(1,.91,.72);
static const float3 Ink = float3(.008,.018,.06);
static const float3 Coral = float3(.96,.047,.032);
static const float3 Sun = float3(1,.55,.064);
static const float3 Sea = float3(.01,.39,.55);

float GlowV(float x,float k) { return exp2(-abs(x)*k); }

float3 Traveler(float2 p,float3 bg,float3 tint)
{
    float2 f = Portrait(p);
    return lerp(bg,Ink+tint*(.06+f.x*f.x),f.y);
}

float3 CloudBank(float2 p,float3 c,float speed)
{
    float2 q = float2(Saw(p.x+_Clock*speed),p.y);
    float d = min(length(q)-.099,length(float2(abs(q.x)-.109,q.y+.036))-.068);
    return lerp(c,Cream,.84*Edge(max(d,-q.y-.086)));
}

float3 Balloon(float3 c,float2 q,float3 dye)
{
    float2 z = q*float2(1-.87*min(q.y,0),.89);
    float d = length(z)-.123;
    float edge = sqrt(saturate(1-dot(z,z)/.015129));
    float seam = atan2(z.x,edge*.123+.0001)*2.2;
    float3 fabric = lerp(dye,Cream,Stripe(seam,.47))*(.51+.48*edge);
    float basket = Box(q+float2(0,.184),float2(.026,.023));
    float cord = Box(float2(abs(q.x)-.022,q.y+.147),float2(.002,.035));
    c = lerp(c,Ink,Edge(min(cord,basket)));
    return lerp(c,fabric,Edge(d));
}

float4 FragBalloonFest(float2 p : TEXCOORD0) : SV_Target
{
    float3 c = lerp(float3(1,.58,.26),float3(.08,.52,.9),p.y+.5);
    c = CloudBank(p-float2(0,.23),c,.049);
    c = CloudBank(p+float2(.38,.21),c,.082);
    for(int i=0;i<6;i++)
    {
        float t = _Clock*.54+i*4.1;
        float2 q = p-float2((i-2.5)*.292+.023*sin(t),.28*cos(t));
        c = Balloon(c,q*(1.22+.15*i),i%2==0 ? Sea : Coral);
    }
    c = Traveler(p,c,Cream);
    return Print(Balloon(c,(p-float2(.47+.09*sin(_Clock),-.12+.18*cos(_Clock)))*.78,Sun));
}

float4 FragGiza(float2 p : TEXCOORD0) : SV_Target
{
    float3 sky = lerp(Sun,float3(.53,.066,.044),.5+p.y);
    sky += Cream*Edge(length(p-float2(-.5,.247))-.157);
    float2 v = p;
    v.x += .007*sin(p.y*94+_Clock*4)*saturate(.6-p.y*3);
    for(int i=0;i<3;i++)
    {
        float2 q = v-float2(.45*(i-1),.217-.09*abs(i-1));
        float3 stone = lerp(float3(.41,.067,.022),float3(.93,.47,.105),Edge(q.x+.36*q.y));
        sky = lerp(sky,stone*(.84+.16*Stripe(q.y*54,.88)),Edge(abs(q.x)+q.y*1.15));
    }
    float3 c = Traveler(p,sky,float3(.99,.48,.11));
    for(int j=0;j<3;j++)
    {
        float ridge = -.291-.075*j+.065*sin(p.x*(5+j)+_Clock*.4+j*3);
        c = lerp(c,float3(.89,.26,.037)/(1+j*j),Edge(p.y-ridge));
    }
    return Print(c);
}

float4 FragCableway(float2 p : TEXCOORD0) : SV_Target
{
    float3 c = float3(.32,.73,.92);
    for(int j=0;j<3;j++)
    {
        float h = .32-.19*j-abs(Saw(p.x*.83+j*.22+_Clock*.012*j))*.95;
        float3 rock = lerp(Sea,Ink,j*.38);
        c = lerp(c,lerp(rock,Cream,Edge(h-p.y-.06-.019*sin(p.x*70))),Edge(p.y-h));
    }
    for(int i=-1;i<=1;i+=2)
    {
        if (i==1) c = Traveler(p,c,float3(.68,.89,1));
        float cable = .22+i*.256*p.x;
        c = lerp(c,Ink,Edge(abs(p.y-cable)-.003));
        float x = Saw(p.x*.71+i*_Clock*.105)/.71;
        float2 q = float2(x,p.y-cable+i*.256*x+.155);
        c = lerp(c,Ink,Edge(Box(q-float2(0,.117),float2(.009,.046))));
        float d = length(max(abs(q)-float2(.081,.058),0))-.026;
        c = lerp(c,i==1 ? Coral : Sun,Edge(d));
        float pane = Box(float2(abs(q.x)-.048,q.y-.015),float2(.042,.041));
        c = lerp(c,Ink+.24*GlowV(q.x-q.y,28),Edge(pane));
    }
    return Print(c);
}

float4 FragBeacon(float2 p : TEXCOORD0) : SV_Target
{
    float2 q = p-float2(-.56,.218);
    float3 c = lerp(float3(.135,.14,.36),Ink,p.y+.5);
    float sea = -.238+.024*sin(17*p.x+_Clock*2);
    c = lerp(c,Sea*(.26+.23*Stripe(p.y*31+sin(p.x*24+_Clock),.19)),Edge(p.y-sea));
    float tower = max(abs(q.x)-.046+.102*q.y,abs(q.y+.254)-.208);
    c = lerp(c,lerp(Cream,Coral,Stripe(q.y*6,.45)),Edge(tower));
    c = lerp(c,Ink,Edge(min(Box(q,float2(.069,.054)),max(abs(q.x)+q.y-.145,.054-q.y))));
    c = Traveler(p,c,float3(.43,.59,.91));
    float angle = .39+.33*sin(_Clock*1.65);
    float2 ray = Turn(q,angle);
    float beam = smoothstep(-.025,.025,.19*ray.x-abs(ray.y))*step(0,ray.x);
    c += Cream*(.45*beam+1.6*GlowV(length(q),18));
    return Print(lerp(c,Cream,Edge(Box(q,float2(.041,.034)))));
}

float4 FragAirliner(float2 p : TEXCOORD0) : SV_Target
{
    float2 q = float2(Saw(p.x*1.06)/1.06,p.y);
    float d = length(max(abs(q)-float2(.114,.241),0))-.17;
    float3 cabin = float3(.38,.42,.52)*(.74+.17*cos(p.x*6));
    cabin += .33*GlowV(d-.044,109)-.28*GlowV(d-.013,112);
    float3 sky = lerp(Cream,float3(.014,.24,.69),p.y+.55);
    sky = CloudBank(p+float2(0,.16),sky,.23);
    sky = CloudBank(p+float2(.38,-.22),sky,.13);
    float2 v = p-float2(0,.034*sin(_Clock));
    float wing = max(abs(v.y+.186-.26*v.x)-.096+.09*v.x,abs(v.x)-.78);
    sky = lerp(sky,lerp(Cream,Coral,step(.62,v.x)),Edge(wing));
    // Keep the camera edges behind the window frame even on a close-up.
    float2 margin = float2(.36/Aspect,.495)*_Crop.zw;
    float2 center = clamp(_Focus,margin,1-margin);
    float2 f = Portrait((center-_Crop.xy)*float2(Aspect,1)/_Crop.zw+q*1.19);
    sky = lerp(sky,Ink+Cream*f.x*f.x,f.y*(.85-.27*step(.45,abs(p.x))));
    return Print(lerp(cabin,sky,Edge(d)));
}

float4 FragIceShelf(float2 p : TEXCOORD0) : SV_Target
{
    float3 c = lerp(Sea,float3(.49,.8,1),p.y+.5);
    c = Traveler(p,c,float3(.46,.88,1));
    c = lerp(c,Cream,Edge(p.y+.349-.017*sin(14*p.x)));
    for(int i=-2;i<=2;i++)
    {
        float t = _Clock*4+i*1.9;
        float2 q = Turn(p-float2(i*.326+.036*sin(t),-.247+.013*abs(cos(t))),.17*cos(t));
        c = lerp(c,Sun,Edge(length(float2(abs(q.x)-.042,(q.y+.126)*2))-.037));
        float body = length(q*float2(1.37,.88))-.12;
        float fin = length(Turn(float2(abs(q.x)-.095,q.y),-.35)*float2(2.7,1))-.078;
        c = lerp(c,Ink,Edge(min(body,fin)));
        c = lerp(c,Cream,Edge(length((q+float2(0,.043))*float2(1.31,1))-.078));
        c = lerp(c,Sun,Edge(length(float2(q.x,(q.y-.048)*1.8))-.027));
        c = lerp(c,Cream,Edge(length(float2(abs(q.x)-.032,q.y-.079))-.01));
    }
    return Print(c);
}

float4 FragSteamRail(float2 p : TEXCOORD0) : SV_Target
{
    float3 c = lerp(float3(.98,.43,.21),float3(.14,.052,.22),p.y+.5);
    c += Sun*Edge(length(p-float2(.48,.17))-.156);
    c = Traveler(p,c,float3(.94,.61,.38));
    float x = Saw(p.x*.315-_Clock*.11)/.315;
    float2 q = float2(x,p.y+.282);
    for(int i=0;i<7;i++)
    {
        float t = frac(_Clock*.67+i/7.0);
        float2 u = q-float2(.133-.61*t,.19+.38*t+.028*sin(8*t));
        c = lerp(c,Cream,(1-t)*Edge(length(u)-.039-.089*t));
    }
    c = lerp(c,Ink,Edge(abs(p.y+.427)-.009));
    float car = Box(q+float2(.459,0),float2(.175,.092));
    float engine = min(Box(q,float2(.225,.067)),Box(q-float2(-.134,.07),float2(.093,.103)));
    engine = min(engine,Box(q-float2(.138,.1),float2(.031,.083)));
    c = lerp(c,Coral,Edge(min(car,engine)));
    float windows = max(abs(Saw(x*11))-.338,Box(q+float2(.459,-.026),float2(.169,.049)));
    c = lerp(c,Sun,Edge(min(windows,Box(q-float2(-.134,.105),float2(.053,.043)))));
    for(int j=-4;j<=1;j++)
    {
        float2 wheel = Turn(q-float2(.143*j,-.084),_Clock*5.46);
        c = lerp(c,Ink,Edge(length(wheel)-.059));
        c += Cream*Edge(length(wheel-float2(.029,0))-.012);
    }
    return Print(c);
}

float4 FragPalmBeach(float2 p : TEXCOORD0) : SV_Target
{
    float3 c = lerp(float3(.99,.37,.071),float3(.68,.052,.42),p.y+.5);
    c += Cream*Edge(length(p-float2(.318,.123))-.174);
    float y = p.y+.091;
    float flicker = sin(y*137+sin(_Clock*2+p.x*39));
    float3 sea = lerp(Sea*.42,Ink,saturate(-y*2));
    sea += Sun*GlowV(p.x-.318+.045*flicker,9)*(.59+.38*flicker);
    c = lerp(c,sea,Edge(y));
    c = Traveler(p,c,float3(.86,.26,.37));
    for(int i=-1;i<=1;i+=2)
    {
        float2 q = float2(p.x*i-.55,p.y-.201-.058*i);
        float trunk = max(abs(q.x-.4*q.y*q.y)-.023+.024*q.y,q.y);
        c = lerp(c,Ink,Edge(trunk));
        for(int j=-3;j<=3;j++)
        {
            float2 v = Turn(q,-1.46+j*.74+.087*sin(_Clock*2+j));
            float width = .048*sin(saturate(v.x/.372)*3.14159);
            width *= .59+.41*Stripe((v.x-.47*abs(v.y))*43,.83);
            float leaf = max(abs(v.y-.38*v.x*v.x)-width,abs(v.x-.186)-.186);
            c = lerp(c,Ink,Edge(leaf));
        }
    }
    return Print(c);
}
