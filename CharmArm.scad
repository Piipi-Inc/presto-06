// SUCKY_CHARM CORP. / PRESTO-06 / millimetres
// Select a part, press F6, then export STL. Assembly views are for inspection.
use <Details/Hardware.scad>
part = "system"; // [assembly,system,wires,tray,padclip,fit,base,shell,sled,pod,dials,camera,turret,upper,fore,jaw,gamepad,openpad,padbody,padface,padhatch,stickfit,knob,yawhood,shoulderhood,wristhood,palmhood,fixedfinger,serviceplug]
brand = "sucky_charm corp.";
upper_length = 52;
fore_length = 49;
servo_length = 24.5;
servo_width = 13.1;
servo_body = [23,12.4,24];
ear_thickness = 2.6;
shaft_offset = 5.5; // shaft to body centre, along the long axis
ear_spacing = 27.8;
ear_pilot = 1.65;
horn_bore = 8.3;
horn_length = 18.5;
horn_blade = 2.0; // single arm, IMG_0300
horn_floor = 1.55; // plastic between underside of horn blade and servo casing
shaft_bore = 6.35;
pot_bore = 7.35;
jack_bore = 10.5;
plate = 3.6;
clamp_x = 11;
clamp_y = 7.55;
pilot = 2.65;
blade_seat = 13.3; // ear underside to installed blade underside
horn_height = blade_seat-horn_floor;
finger_lift = horn_height-8;
shoulder = 45;
elbow = -60;
grip = 0;
yaw = 0;
base_tool = "none"; // [none,camera,pod,sled]
wrist_tool = "none"; // [none,sled,pod]
stage = 4;
layer = "all";
detailed = true;
leads="all"; // [all,BASE,LIFT,ELBOW,GRIP,off]
lead_report=false;
$fn=64;

module post(x,y,r,h,z=0) { translate([x,y,z]) cylinder(r=r,h=h); }
module bore(x,y,d) { post(x,y,d/2,80,-25); }
module slab(x,y,w,d,h,r=3,z=0) {
    hull() for (i=[-1,1],j=[-1,1]) post(x+i*(w/2-r),y+j*(d/2-r),r,h,z);
}
module spine(x1,y1,r1,x2,y2,r2,h,z=0) {
    hull() {post(x1,y1,r1,h,z);post(x2,y2,r2,h,z);}
}
module shaft_mark() {post(0,-8.25,1.15,.6,plate-.04);}
module sg_cut() {
    translate([shaft_offset-servo_length/2,-servo_width/2,-1]) cube([servo_length,servo_width,8]);
    for (i=[-1,1]) bore(shaft_offset+i*ear_spacing/2,0,ear_pilot);
}
module horn_cut() {
    bore(0,0,horn_bore);
    spine(0,0,4.6,horn_length-2.7,0,2.9,8,horn_floor);
    for (j=[-1,1]) translate([clamp_x,j*clamp_y,0]) {
        bore(0,0,3.35);
        translate([0,0,-0.01]) cylinder(d=5.75/cos(30),h=2.57,$fn=6);
    }
}
module nameplate(x,y,z,s) {
    translate([x,y,z-0.05]) linear_extrude(0.65)
        text(brand,size=s,font="Liberation Sans:style=Bold",halign="center",valign="center");
}
module fit() {
    difference() {
        slab(0,0,112,30,plate);
        translate([-42,0,0]) sg_cut();
        translate([-9,0,0]) horn_cut();
        bore(23,0,pot_bore); bore(42,0,jack_bore);
    }
}
module foot() {
    difference() {slab(0,0,17,17,30,4);bore(0,0,pilot);}
}
module ellipse(rx,ry,z) { translate([0,0,z]) scale([rx,ry,1]) cylinder(r=1,h=.12,$fn=128); }
module stations() {for (x=[-36,36],y=[-22,22]) translate([x,y,0]) children();}
case_h=48;
module main_site(){
    translate([61,0,16])rotate([0,-90,0])children();
}
module pad_passage(wall,level){
    translate([0,wall,level-8])slab(0,0,13,16,12,1.3);
    for(i=[-1,1]) translate([i*5.4-1.6,wall-8,level-12.5])cube([3.2,16,2.1]);
}
carrier_z=6.6;
usb_x = grid_x(5);
usb_z = carrier_z + 1.6 + 2.54 + 1.2 + 1.75;
module usb_section(y, w, h, radius) {
    translate([usb_x,y,usb_z])rotate([90,0,0])slab(0,0,w,h,.025,radius);
}
module usb_lip() {
    hull() {
        usb_section(48.025,26,19,4);
        usb_section(51,32,25,7);
    }
}
module usb_profile(angle) {
    growth=1-cos(angle);
    usb_section(48+5.025*sin(angle),20+13*growth,13.6+9*growth,3+4.5*growth);
}
module usb_entry() {
    hull() {
        usb_section(46,20,13.6,3);
        usb_profile(0);
    }
    for(a=[0:5:85])hull() {
        usb_profile(a);
        usb_profile(a+5);
    }
}
module pedestal(z,d,flare,wall=0){
    slab(0,-flare/2,122+2*d-2*wall,106+flare+2*d-2*wall,.1,37+d-wall,z);
}
module pedestal_body(){
    difference(){
        union(){
            hull(){pedestal(0,-1,8);pedestal(2.4,1.3,8);pedestal(5,1.3,8);}
            hull(){pedestal(4.9,1.3,8);pedestal(8,0,8);}
            hull(){pedestal(7.9,0,8);pedestal(44,0,0);pedestal(case_h-.1,-.8,0);}
        }
        hull(){pedestal(2.4,0,8,3);pedestal(44,0,0,3);pedestal(case_h+1,-.8,0,3);}
    }
}
module shell(){
    difference(){
        union(){
            pedestal_body();
            stations() cylinder(r=5.8,h=case_h);
            carrier_supports();
            usb_lip();
            main_site() cylinder(r=10,h=3.6);
        }
        stations()post(0,0,1.75,11,case_h-10);
        for(x=[-36,36],y=[-22,22]){
            translate([x,y,case_h-5.5])cylinder(d=5.85/cos(30),h=2.75,$fn=6);
            translate([x-(x>0?10:0),y-2.925,case_h-5.5])cube([10,5.85,2.75]);
        }
        main_site(){
            post(0,0,jack_bore/2,16,-1);
            post(0,0,8.7,14,plate);
        }
        usb_entry();
        translate([-25,46,case_h-9])cube([22,12,12]);
        rotate([0,0,90])pad_passage(61,case_h);
    }
}
module camera_bracket(){
    difference(){
        union(){
            slab(0,4,26,18,3.2,4);
            slab(0,21,59,25,3.2,4);
            translate([0,31,23]) rotate([90,0,0]) slab(0,0,60,46,3.2,3);
            for(x=[-26,24]) hull(){
                translate([x,13,2.2]) cube([2.4,17,1]);
                translate([x,28,2.2]) cube([2.4,2,13]);
            }
        }
        dock_holes(false);
        for(x=[-23,23],z=[11,36]) translate([x,34,z]) rotate([90,0,0])
            spine(-3,0,1.8,3,0,1.8,8);
        translate([0,34,25]) rotate([90,0,0]) slab(0,0,32,24,8,4);
    }
}
// Two M3 nuts, 16 mm pitch. Both stations use the same accessory tongue.
dock_pitch=16;
module dock_holes(trapped=true){
    for(i=[-1,1]) translate([i*dock_pitch/2,0,0]){
        bore(0,0,3.5);
        if(trapped) translate([0,0,-.02]) cylinder(d=5.8/cos(30),h=2.58,$fn=6);
    }
}
module accessory(motor=false){
    difference(){
        union(){
            slab(0,4.7,26,16.3,3.2,4);
            if(motor) slab(0,20,40,25,3.2,5);
            else slab(0,18,32,19,3.2,5);
        }
        dock_holes(false);
        if(motor) translate([-shaft_offset,21,0]) sg_cut();
        else for(x=[-10,10]) spine(x,14,1.8,x,23,1.8,6,-1);
    }
}
module base() {
    difference() {
        union(){
            hull(){pedestal(0,-1.45,0);pedestal(.85,-.8,0);pedestal(1.7,-1,0);pedestal(plate-.1,-3,0);}
            difference(){
                hull(){
                    post(0,0,33,.2,plate-.1);
                    post(0,0,29,.2,6.6);
                    post(0,0,26.8,.2,12.7);
                    post(0,0,25.9,.2,14.25);
                }
                post(0,0,23.2,15,plate-.15);
            }
            stations() hull(){
                post(0,0,8.5,.15,plate-.1);
                post(0,0,5.25,.25,plate+2.55);
            }
            shaft_mark();
        }
        stations()post(0,0,3.55,5,plate);
        nameplate(0,-41,plate-.46,3.2);
        sg_cut();stations() bore(0,0,3.5);
        translate([-38,0,0]) rotate([0,0,90]) dock_holes();
    }
}
module vertical_plate() {translate([0,19,31]) rotate([90,0,0]) children();}
module turret() {
    difference() {
        union() {
            hull(){post(0,0,26,1);post(0,0,25.1,1,2.6);post(15,13,9,plate);}
            shoulder_back();
            vertical_plate()rotate([0,0,180])jacket(0);
            vertical_plate() shaft_mark();
            vertical_plate() hull(){
                spine(-11,-26,3.5,23,-26,4.7,plate);
                spine(-8,0,10,19,0,9.5,plate);
            }
            for(x=[-12,22]) hull() {
                translate([x,18,2]) cube([2.6,1,18]);
                translate([x,0.5,2]) cube([2.6,18.5,1.6]);
            }
        }
        horn_cut();
        vertical_plate() sg_cut();
    }
}
module jacket(L) {
    difference(){
        hull(){
            slab(L-5.5,0,27.4,17.3,.25,4.1,-.1);
            slab(L-5.5,0,27.4,17.3,.25,4.1,-13.7);
            slab(L-5.5,0,24.8,14.7,.25,2.8,-15.45);
        }
        slab(L-5.5,0,24.65,14.1,14.8,1.45,-14.05);
        translate([L+1.6,-5.1,-16])cube([10,10.2,11.2]);
    }
}
module link_outline(L) {
    hull(){
        post(0,0,10.6,plate);
        post(11,0,12.15,plate);
        post(L,0,10.2,plate);
    }
    jacket(L);
}
module link(L,fixed=false) {
    difference() {
        union() {
            link_outline(L);
            if(fixed) {
                slab(30,-10.9,27,15,plate,4);
                hull(){post(L-6,7.8,3.0,plate);post(L,19,4.7,plate);}
                spine(L,19,4.7,L+15,19,4.7,plate);
            }
        }
        horn_cut();
        if(fixed) {translate([30,-13.6,0]) dock_holes();translate([L,0,0]) fixed_mount();}
        spine(21.3,0,2,L-24,0,2.1,8,-1);
        post(L,8.25,1.15,.8,plate-.5);
        translate([L,0,0]) rotate([0,0,180]) sg_cut();
    }
}
stick_pitch_x=19.9;
stick_pitch_y=26.4;
stick_pivot_x=1;
stick_pivot_y=1;
stick_seat=7.8;
stick_y=11.5;
pad_height=26.4;
deck_thickness=3.6;
carrier_y=12;

carrier_hole_x=23;
carrier_hole_y=33;
function stick_x(i)=56*i;
function grid_x(row)=(9.5-row)*2.54;
function grid_y(col)=carrier_y+(12.5-col)*2.54;
grip_center = 71;
grip_length = 56;
grip_radius = 20;
pad_wall = 2.45;
lid_stations = [[37,38],[33,-16]];
hatch_x = 30;
lid_seat = 1.75;
hatch_seat = 1.45;

module pad_station(x,y,r,inset){
    hull(){
        post(x,y,r-9,.12,inset);
        post(x,y,r-6.2-inset*.35,.12,2.4+inset);
        post(x,y,r-2.2-inset*.85,.12,6.6+inset);
        post(x,y,r-inset,.12,12);
        post(x,y,r-inset,.12,21);
        post(x,y,r-1-inset,.12,25);
        post(x,y,r-2.7-inset,.12,28-inset*.45);
        post(x,y,r-5.3-inset,.12,pad_height+deck_thickness-.12-inset);
    }
}
module palm(i,inset){
    hull(){
        pad_station(55*i,14,29.5,inset);
        post(grip_center*i,-grip_length,9-inset*.35,.25,inset);
        post(63*i,-30,10-inset*.35,.25,inset);
        translate([grip_center*i,-grip_length,19.5])
            scale([1,1,.975]) sphere(r=grip_radius-inset,$fn=72);
        translate([63*i,-30,18.5])
            scale([1,1,.86]) sphere(r=21.5-inset,$fn=72);
    }
}
module pad_shape(inset=0){
    hull()for(i=[-1,1]){
        pad_station(55*i,14,29.5,inset);
        pad_station(23*i,35,20,inset);
        pad_station(23*i,-11,19,inset);
    }
    for(i=[-1,1]){
        palm(i,inset);
        for(j=[0:5])hull(){
            for(t=[j/6,(j+1)/6]){
                x = 23*(1-t)*(1-t) + 2*47*t*(1-t) + 56*t*t;
                y = -18 - 21*t*t;
                pad_station(x*i,y,12,inset);
            }
            pad_station(49*i,0,13,inset);
        }
    }
}
module pad_skin(){
    difference(){
        pad_shape();
        pad_shape(pad_wall);
    }
}
module lid_points(){
    for(i=[-1,1],p=lid_stations) translate([i*p.x,p.y])children();
}
module hatch_points(){
    for(i=[-1,1]) translate([i*hatch_x,5])children();
}
module stick_origin(i){
    translate([stick_x(i)-stick_pivot_x,stick_y-stick_pivot_y])children();
}
module stick_diagonal(){
    for(j=[-1,1])translate([j*stick_pitch_x/2,j*stick_pitch_y/2])children();
}
module stick_pilots(){
    stick_diagonal()post(0,0,pilot/2,stick_seat,.8);
}
module carrier_supports(){
    for(i=[-1,1],j=[-1,1])translate([i*carrier_hole_x,carrier_y+j*carrier_hole_y])difference(){
        slab(0,-j*.5,6.4,6.4,carrier_z,1.4);
        translate([-1.6,-5,3.3])cube([3.2,10,1.9]);
        post(0,0,1.4,carrier_z,4.2);
    }
}
module palm_lip(i){
    intersection(){
        translate([-105,-80,pad_height-3.2])cube([210,41,5.2]);
        difference(){
            union(){
                intersection(){
                    palm(i,1.6);
                    translate([-105,-80,0])cube([210,60,pad_height]);
                }
                palm(i,3.42);
            }
            palm(i,4.75);
            intersection(){
                palm(i,3.5);
                translate([-105,-80,0])cube([210,60,pad_height-1.6]);
            }
        }
    }
}
module pad_body(){
    difference(){
        union(){
            intersection(){
                pad_skin();
                translate([-110,-90,0]) cube([220,160,pad_height]);
            }
            for(i=[-1,1])palm_lip(i);
            hatch_points() cylinder(r=4.3,h=pad_height);
            intersection(){
                pad_shape();
                lid_points() cylinder(r=4.8,h=pad_height);
            }
            for(i=[-1,1])stick_origin(i)stick_diagonal()cylinder(r=3.75,h=stick_seat);
        }
        lid_points()post(0,0,pilot/2,10,pad_height-9);
        hatch_points()post(0,0,pilot/2,10,pad_height-9);
        for(i=[-1,1])stick_origin(i)stick_pilots();
        pad_passage(55,pad_height);
    }
}
module pad_hatch_form(g,h,z){
    hull(){
        slab(0,12,43+g*2,51+g*2,h,11+g,z);
        spine(-hatch_x,5,4.75+g,hatch_x,5,4.75+g,h,z);
    }
}
module pad_legend(x,y,s,fs) {
    translate([x,y,3.05]) linear_extrude(8)
        text(s,size=fs,halign="center",font="Liberation Sans:style=Bold");
}
module pad_face(){
    difference(){
        union(){
            intersection(){
                translate([0,0,-pad_height])pad_shape();
                translate([-110,-90,0])cube([220,160,20]);
            }
            lid_points() hull(){
                post(0,0,6.1,.1,2.85);
                post(0,0,4.65,.12,4.93);
            }
        }
        for(i=[-1,1])intersection(){
            translate([0,0,-pad_height])palm(i,3);
            translate([-110,-90,-1])cube([220,80,18]);
        }
        lid_points(){
            bore(0,0,3.5);
            post(0,0,3.25,18,lid_seat);
        }
        for(i=[-1,1]){
            translate([stick_x(i),stick_y,-.1])cylinder(r1=18.8,r2=20.45,h=3.85);
            post(stick_x(i),stick_y,20.45,16,3.72);
            difference(){
                post(stick_x(i),stick_y,21.65,14,3.15);
                post(stick_x(i),stick_y,20.9,16,3.0);
            }
        }
        pad_hatch_form(-2.2,6,-1);pad_hatch_form(.22,8,1.61);
        post(0,38.5,3,2.4,1.5);
        translate([0,-21,0])dock_holes();
        pad_legend(-49,34,"XYZ",2.5);
        pad_legend(49,34,"GRIP",2.5);
    }
}
module pad_hatch(){
    difference(){
        hull(){
            pad_hatch_form(-.15,1.4,0);
            pad_hatch_form(-.6,.2,4.7);
        }
        hatch_points() {
            bore(0,0,3.55);
            post(0,0,3.25,6,hatch_seat);
        }
        for(x=[-10:5:10])translate([x,21,-1])rotate([0,0,-20])
            slab(0,0,2,15-abs(x)*.44,7,.98);
        translate([0,1.5,4.32])linear_extrude(1)
            text("PRESTO",size=3.6,halign="center",font="Liberation Sans:style=Bold");
    }
}
module stick_fit(){
    difference(){
        union(){
            slab(0,0,30,36,1.8,4);
            stick_diagonal()cylinder(r=3.75,h=stick_seat);
        }
        stick_pilots();
        bore(stick_pivot_x,stick_pivot_y,9);
    }
}
module carrier_preview(){
    color("#85392c")difference(){
        translate([-25,carrier_y-35,carrier_z])cube([50,70,1.6]);
        for(i=[-1,1],j=[-1,1])bore(i*carrier_hole_x,carrier_y+j*carrier_hole_y,2.6);
    }
    nano_z=carrier_z+1.6+2.54;
    for(row=[2,8]){
        color("#202422")translate([grid_x(row)-1.27,grid_y(17)-1.27,carrier_z+1.6])cube([2.54,38.1,2.54]);
        for(col=[3:17])color("#b99d60")translate([grid_x(row)-.32,grid_y(col)-.32,carrier_z-2])cube([.64,.64,9]);
    }
    color("#20466d")translate([grid_x(5)-9,grid_y(3)+4.2-43.1,nano_z])cube([18,43.1,1.2]);
    translate([usb_x,grid_y(3)+6.65,usb_z])rotate([90,0,0]){
        color("#b6b8b6") difference(){
            slab(0,0,9.4,3.5,7.5,1.65);
            slab(0,0,8.7,2.8,6.6,1.3,-.1);
        }
        color("#252c37")slab(0,0,6.6,.65,5.5,.3,1.1);
    }
    color("#202422")translate([grid_x(5)-2,grid_y(3)-13,nano_z-2])cube([4,10,2]);
}
module capacitor_preview(){
    color("#233766") post(grid_x(17),grid_y(21.5),2.6,12,carrier_z+1.6);
    for(col=[21,22]) color("#b6b8b6") post(grid_x(17),grid_y(col),.25,4,carrier_z-2);
}
module jack_preview(){
    color("#b6b8b6") difference(){
        union(){
            post(0,0,6.1,2,-3);
            post(0,0,5,10,-1);
            translate([0,0,plate+.45]) cylinder(d=13.5/cos(30),h=1.8,$fn=6);
            post(0,0,7,.45,plate);
        }
        post(0,0,2.85,10,-3.1);
    }
    color("#272827"){
        difference(){post(0,0,7.5,1,-1);post(0,0,5,1.2,-1.1);}
        post(0,0,4.3,4.8,9);
    }
    color("#b6b8b6"){
        post(0,0,1.15,8,-2);
        translate([-3.95,-1.3,13.8]) cube([.45,2.6,8.7]);
        post(0,0,.8,5.6,13.8);
    }
}
module stick_preview(){
    if(detailed && stick_pivot_x==1 && stick_pivot_y==1 && stick_pitch_x==19.9 && stick_pitch_y==26.4){
        hd_stick();
        hd_thumb();
    }else stick_envelope();
}
module stick_envelope(){
    color("#283a31")difference(){
        translate([-13.4,-15.6,0])cube([26.8,33.8,1.6]);
        for(i=[-1,1],j=[-1,1])bore(i*stick_pitch_x/2,j*stick_pitch_y/2,3.6);
    }
    for(n=[-2:2])color("#b6b8b6")translate([n*2.54-.32,15.5,3])cube([.64,7.5,.64]);
    translate([stick_pivot_x,stick_pivot_y,0]){
        color("#6a7479")translate([-7.5,-7.5,1.6])cube([15,15,11]);
        color("#2c3333"){
            cylinder(r=4,h=26);
            translate([0,0,12])cylinder(r1=13,r2=6,h=8);
            post(0,0,10,5,25);
        }
    }
}
module pad_preview(open=false){
    color("#303735")pad_body();
    for(i=[-1,1]) stick_origin(i) stick_diagonal() item("steel") translate([0,0,stick_seat+(detailed?1.64:1.6)-8]) bolt3(8);
    for(i=[-1,1])stick_origin(i)translate([0,0,stick_seat])stick_preview();
    if(!open){
        lid_points() item("steel") translate([0,0,pad_height+lid_seat-8]) bolt3(8);
        hatch_points() item("steel") translate([0,0,pad_height+1.61+hatch_seat-8]) bolt3(8);
        color("#e7e1d2")translate([0,0,pad_height])pad_face();
        color("#e86431")translate([0,0,pad_height+1.61])pad_hatch();
    }
}
module knob() {
    difference(){
        union(){cylinder(d=18,h=13);spine(0,4,1.5,0,7.8,1,0.8,12.98);}
        post(0,0,shaft_bore/2,11,-.1);
        translate([0,0,5.6]) rotate([0,90,0]) cylinder(d=pilot,h=12);
    }
}
module servo_model() {
    difference(){
        union(){
            slab(shaft_offset,0,servo_body.x,servo_body.y,servo_body.z,1,plate-17);
            slab(shaft_offset,0,32.5,12,ear_thickness,1.2,plate);
            post(0,0,6,4.1,plate+7);post(6,0,2.55,4.1,plate+7);
            post(0,0,2.4,2.9,plate+11.1);
        }
        for(i=[-1,1]) bore(shaft_offset+i*ear_spacing/2,0,2.0);
    }
}
module nut3() {if(detailed)hd_nut();else difference(){cylinder(d=5.5/cos(30),h=2.4,$fn=6);bore(0,0,2.55);}}
module bolt3(len) {
    if(detailed && len==8) translate([0,0,len])hd_m8();
    else if(detailed && len==10) translate([0,0,len])hd_m10();
    else bolt_envelope(len);
}
module bolt_envelope(len) {
    cylinder(d=2.9,h=len);
    translate([0,0,len-.05]) difference(){
        cylinder(d=5.5,h=3);translate([0,0,1.4]) cylinder(d=2.5/cos(30),h=2,$fn=6);
    }
}
module item(key) {
    shade = key=="black" ? "#343535" : key=="steel" ? "#c4cbd3" : key=="blue" ? "#465552" : key=="red" ? "#d0683a" :
            key=="motor" ? "#387485" : key=="white" ? "#f5efda" : "#e7e1d2";
    if(layer=="all" || layer==key) color(shade) children();
}
module installed_tool(kind){
    if(kind!="none"){
        item("ivory"){
            if(kind=="camera") camera_bracket();
            if(kind=="sled") accessory();
            if(kind=="pod") accessory(true);
        }
        for(i=[-1,1]) translate([i*dock_pitch/2,0,0]) item("steel"){
            translate([0,0,-4.8]) bolt3(8);
            translate([0,0,-3.5]) nut3();
        }
    }
}
module phillips_head(r,h){
    difference(){
        cylinder(r=r,h=h);
        for(a=[0,90]) rotate([0,0,a]) translate([-r*.72,-r*.15,h-.48]) cube([r*1.44,r*.3,1]);
    }
}
module installed_servo(){
    if(detailed && shaft_offset==5.5 && servo_body==[23,12.4,24] && ear_thickness==2.6 && ear_spacing==27.8){
        if(layer=="all" || layer=="motor")translate([0,0,plate-3.6])hd_motor();
    } else item("motor") servo_model();
    for(i=[-1,1]) item("steel") translate([shaft_offset+i*ear_spacing/2,0,plate+ear_thickness]){
        if(detailed)hd_mount();else {
        phillips_head(2.5,2);
        translate([0,0,-7.2]) cylinder(d1=.2,d2=1.9,h=1.4);
        post(0,0,.95,5.8,-5.8);
        }
    }
}
// Service covers double as servo-horn clamps. Outer faces lie on the print bed.
cap_top = 13.4;
module oval(x,y,rx,ry,z,h=.14){
    translate([x,y,z]) scale([rx,ry,1]) cylinder(r=1,h=h);
}
module shield_slice(k,z,inset=0){
    L=k=="shoulderhood"?upper_length:fore_length;
    long=k=="shoulderhood" || k=="wristhood";
    hull(){
        post(0,0,11.9-inset,.14,z);
        post(10,0,12.85-inset,.14,z);
        if(long) oval(L,0,12.75-inset,(k=="wristhood"?9.6:11.5)-inset,z);
        if(k=="palmhood") post(16,-1.4,7.5-inset,.14,z);
    }
}
module hood_world(k){
    long=k=="shoulderhood" || k=="wristhood";
    L=k=="shoulderhood"?upper_length:fore_length;
    difference(){
        union(){
            difference(){
                hull(){shield_slice(k,plate+.21,.75);shield_slice(k,4.85);
                    shield_slice(k,10.9);shield_slice(k,12.15,.5);shield_slice(k,cap_top-.14,1.85);}
                hull(){shield_slice(k,2.3,1.5);shield_slice(k,10.65,1.35);shield_slice(k,11.5,2.6);}
            }
            // Thick fastening bosses carry the clamp load directly into the frame.
            for(y=[-clamp_y,clamp_y]) post(clamp_x,y,3.85,9.3,plate);
            slab(clamp_x,0,6.5,20,4.9,2.3,7.55);
            slab(clamp_x,0,4.7,3.8,8-horn_floor-horn_blade,1.2,horn_floor+horn_blade);
        }
        for(y=[-clamp_y,clamp_y]){
            bore(clamp_x,y,3.5);
            post(clamp_x,y,3.1,8,8.4);
        }
        if(long){
            spine(L,0,6.65,L-6,0,3.15,18,-1);
            translate([L-22.6,-6.8,2.4]) cube([34.2,13.6,6.5]);
        }
        if(k=="wristhood") translate([16,-35,2.4]) cube([29,25.9,15]);
        if(k=="yawhood") {
            translate([-16,-.05,-1]) cube([7.15,8.5,13]);
            translate([21.5,0,-1]) cube([5,12,13]);
        }
        bore(0,0,6.35);
        post(0,0,5.9,5,cap_top-1);
        post(0,5.5,1.25,2,cap_top-.90);
        difference(){post(0,0,7.45,1,cap_top-.48);post(0,0,6.65,2,cap_top-.55);}
    }
}
module serviceplug(){
    difference(){
        union(){
            cylinder(d1=11.2,d2=11.63,h=.35);
            post(0,0,5.815,.85,.35);
            post(0,0,3.06,2.25,1.18);
            translate([0,0,2.4]) cylinder(d1=6.57,d2=5.96,h=.7);
        }
        translate([-.48,-4,1.5]) cube([.96,8,2.2]);
        translate([2.35,-.35,-.1]) cube([2.30,.7,.41]);
    }
}
module tip_grooves(y){
    for(x=[35.6,38,40.4,42.8]) translate([x,y,-1]) rotate([0,0,32]) cube([.9,1.15,25]);
}
module printed_hood(k){translate([0,0,cap_top]) rotate([180,0,0]) hood_world(k);}
module use_hood(k){translate([0,0,cap_top]) rotate([180,0,0]) printed_hood(k);}
module finger_section(x,y,w,bottom,top){
    hull(){oval(x,y,1.15,w,bottom);oval(x,y,1.4,w+.28,bottom+.65);oval(x,y,1.3,w,top-.14);}
}
module fixedfinger(){
    difference(){
        union(){
            // The broad root encloses both screw heads; its toe clears the moving knuckle.
            hull(){
                oval(-2,16.3,5.9,5.0,0);oval(13,19.1,7.6,5.7,0);
                oval(-2,16.3,6.6,5.8,1.6);oval(13,19.1,8.0,6.1,1.6);
                oval(-1,17.4,5.5,5.1,5.55);oval(13,19.1,6.8,5.2,6.65);
            }
            spine(0,19,4.4,15,19,4.4,3.3);
            hull(){finger_section(10,20,3,0,3.3);finger_section(24,21,3.8,6.6,13.5);}
            hull(){finger_section(24,21,3.8,6.6,13.5);slab(37.2,18.9,16,6.8,6.6,2,11.2);}
        }
        for(x=[0,15]) bore(x,19,3.45);
        for(x=[0,15]) post(x,19,3.05,14,3.3);tip_grooves(14.98);
    }
}
module movingfinger(){
    difference(){
        union(){
            spine(0,0,8.6,11,0,12.2,plate);
            hull(){finger_section(13,-2,5.1,0,3.6);slab(29,-5.7,10,7,5.6,3);}
            hull(){slab(29,-5.7,10,7,5.6,3);slab(37.2,-4.75,16,6.8,5.9,2);}
        }
        horn_cut();tip_grooves(-2.15);
        translate([-15,-25,plate]) cube([40,50,12]);
    }
}
module fixed_mount(){
    for(x=[0,15]){
        bore(x,19,3.45);
        translate([x,19,-.02]) cylinder(d=5.8/cos(30),h=2.58,$fn=6);
    }
}
module shoulder_back(){
    difference(){
        hull(){
            slab(5,16,40,17,1.5,7,2);
            slab(5,21,39,21,1.0,8,13);
            slab(5,25,34,25,1.0,9,29);
            slab(5,24,29,18,1.0,7,37);
        }
        hull(){slab(5,24,34,19,1,6,6);slab(5,26,31,20,1,6,33);}
        translate([-8.5,8,23.5]) cube([28,39,15]);
        translate([-23,-23,3.6]) cube([54,38.65,38]);
        vertical_plate() sg_cut();
    }
}

module receiver(k) {
    for(j=[-1,1]) item("steel") translate([clamp_x,j*clamp_y,.12]) nut3();
    for(j=[-1,1]) item("steel") translate([clamp_x,j*clamp_y,.4]) bolt3(8);
    if(detailed && horn_floor==1.55 && horn_blade==2)item("white")hd_horn();else item("white") {
        difference(){
            union(){
                spine(0,0,3.65,15.5,0,2.5,horn_blade,horn_floor);
                post(0,0,3.65,1.9+horn_blade+1.4,horn_floor-1.9);
            }
            bore(0,0,2.2);
            post(0,0,2.41,2.75,horn_floor-2);
        }
    }
    item("steel") translate([0,0,horn_floor+horn_blade+1.4]) {if(detailed)hd_shaft();else phillips_head(1.5,1.45);}
    item("ivory") use_hood(k);
    item("red") translate([0,0,cap_top+.20]) rotate([180,0,0]) serviceplug();
}
module digit_chain() {
    item("ivory") link(fore_length,true); receiver("wristhood");
    translate([fore_length,0,plate]) {item("black") fixedfinger();for(x=[0,15]) item("steel"){translate([x,19,-4.7]) bolt3(8);translate([x,19,-3.5]) nut3();}}
    translate([30,-13.6,plate]) rotate([0,0,180]) installed_tool(wrist_tool);
    translate([fore_length,0,0]) {
        rotate([0,0,180]) installed_servo();
        if(stage>=4) translate([0,0,plate+horn_height]) rotate([0,0,grip]) {
            item("black") movingfinger();receiver("palmhood");
        }
    }
}
module padclip(){
    difference(){
        slab(0,0,11.8,22,12,1.3);
        for(j=[-1.5,-.5,.5,1.5]){
            translate([-4.4,j*5.08-1.94,1.5])cube([8.8,3.88,12]);
            translate([-3.55,j*5.08-1.28,-1])cube([7.1,2.56,4]);
        }
        translate([-5.96,-11.05,-1])rotate([0,0,45])cube([2.4,2.4,15],center=true);
    }
}
module pad_input(){
    color("#00a18e")translate([grid_x(13),grid_y(20),carrier_z+20.6])rotate([180,0,0])padclip();
    for(col=[17,19,21,23]){
        item("black")translate([grid_x(13),grid_y(col),carrier_z+1.6+2.54])slab(0,0,8.4,3.6,14.8,.4);
        color("#d89429")translate([grid_x(13),grid_y(col),carrier_z+1.6])slab(0,0,7.62,2.54,2.54,.2);
    }
}
module control_tray(){
    item("ivory")shell();
    if(detailed && carrier_y==12 && carrier_z==6.6 && carrier_hole_x==23 && carrier_hole_y==33 && plate==3.6){
        hd_pcb();
        main_site() hd_jack();
        if(layer=="all" || layer=="black"){
            color("#00a18e")translate([grid_x(13),grid_y(20),carrier_z+20.6])rotate([180,0,0])padclip();
            for(col=[17,19,21,23])translate([grid_x(13),grid_y(col),carrier_z+1.6+2.54])hd_socket();
            for(col=[5,7,9,11])translate([grid_x(14),grid_y(col),carrier_z+1.6+2.54])hd_socket();
        }
    } else tray_envelope();
}
module tray_envelope(){
    carrier_preview();
    capacitor_preview();
    main_site() jack_preview();
    pad_input();
    for(col=[5,7,9,11]) {
        color("#202422") translate([grid_x(15)-1.27,grid_y(col)-1.27,carrier_z+1.6]) cube([7.62,2.54,2.54]);
        for(row=[13:15]) color("#b99d60") translate([grid_x(row)-.32,grid_y(col)-.32,carrier_z-2]) cube([.64,.64,12.14]);
        color("#304457") translate([grid_x(14),grid_y(col),carrier_z+1.6+2.54])slab(0,0,8.4,3.6,14.8,.4);
    }
    for(col=[20,21]) color("#b99d60") translate([grid_x(4)-.32,grid_y(col)-.32,carrier_z-2]) cube([.64,.64,12.14]);
}
module assembly() {

    item("ivory") base();
    translate([-38,0,plate]) rotate([0,0,90]) installed_tool(base_tool);
    translate([0,0,-case_h]) control_tray();
    stations() {
        item("black") translate([0,0,-6.4]) bolt3(10);
        item("steel") translate([0,0,-5.35]) nut3();
    }
    installed_servo();
    if(stage>=1) translate([0,0,plate+horn_height]) rotate([0,0,yaw]) {
        item("ivory") turret();receiver("yawhood");
        vertical_plate() {
            installed_servo();
            if(stage>=2) translate([0,0,plate+horn_height]) rotate([0,0,shoulder]) {
                item("ivory") link(upper_length);receiver("shoulderhood");
                translate([upper_length,0,0]) {
                    rotate([0,0,180]) installed_servo();
                    if(stage>=3) translate([0,0,plate+horn_height]) rotate([0,0,elbow]) digit_chain();
                }
            }
        }
    }
}
if(part=="assembly"){assembly();sg90_leads();if(layer=="all")pad_cord();}
if(part=="wires")sg90_leads();
if(part=="padclip")padclip();
if(part=="tray"){control_tray();translate([0,0,case_h])pad_cord();}
if(part=="fit") fit();
if(part=="base") base();
if(part=="shell") shell();
if(part=="sled") accessory();
if(part=="pod") accessory(true);
if(part=="camera") camera_bracket();
if(part=="dials") difference(){
    union(){slab(0,4,26,18,3.2,4);slab(0,22,58,27,3.2,5);}
    dock_holes(false);
    for(x=[-14,14]){bore(x,22,pot_bore);translate([x-2.5,28,-1]) cube([5,3.2,7]);}
}
if(part=="turret") turret();
if(part=="upper") translate([0,0,plate]) rotate([180,0,0]) link(upper_length);
if(part=="fore") translate([0,0,plate]) rotate([180,0,0]) link(fore_length,true);
if(part=="jaw") movingfinger();
if(part=="serviceplug") serviceplug();
if(part=="fixedfinger") fixedfinger();
if(part=="yawhood" || part=="shoulderhood" || part=="wristhood" || part=="palmhood") printed_hood(part);
if(part=="padbody") pad_body();
if(part=="padhatch") pad_hatch();
if(part=="stickfit") stick_fit();
if(part=="gamepad") pad_preview();
if(part=="openpad") pad_preview(true);
if(part=="padface") pad_face();
if(part=="knob") knob();

function lead_routes() = [["BASE", [[-6, 0, -10.5, 0, 1, 0], [-11, 0, -10.5, 0, 1, 0], [-17, -8, -5, 0, 0, 1], [-22, -21, -8, 1, 0, 0], [-22, -26, -18, 1, 0, 0], [-13, -40.61728346618746, -18, 0.3, 0, 1], [31, -40.61728346618746, -18, 0.3, 0, 1], [48, -29, -18, 1, 0, 0], [49, 31, -16, 1, 0, 0], [31, 38, -14, 0.3, 0, 1], [1, 42, -14, 0.3, 0, 1], [-11.43, 36, -13, 0.3, 0, 1], [-11.43, 31.05, -9, 1, 0, 0], [-11.43, 31.05, -22.46, 1, 0, 0]]], ["LIFT", [[-6, 29.5, 46.35, 0, 0, 1], [-7.65, 29.5, 46.35, 0, 0, 1], [-7.65, 34, 46.35, 0, 0, 1], [-7.6, 42, 46.35, 0, 0, 1], [-18, 49, 44, 0, 0.3, 1], [-24, 53, 31, 0.5, 1, 0], [-25, 60, 14, 1, 0, 0], [-21, 62, -4.5, 1, 0, 0], [-21, 45, -4.5, 1, 0, 0], [-35, 40, -9, 0.3, 0, 1], [-52, 37, -16, 1, 0, 0], [-56, -10.977274658495372, -24, 1, 0, 0], [-39, -11.977274658495372, -24, 0.3, 0, 1], [-27, -9.977274658495372, -18, 1, 0, 0], [-25, 26, -18, 1, 0, 0], [-22, 26, -11, 0, 1, 0], [-11.43, 25.97, -11, 1, 0, 0], [-11.43, 25.97, -22.46, 1, 0, 0]]], ["ELBOW", [[41.01219330881976, 14.15, 87.36219330881976, 0.707, 0, -0.707], [48.79036790187178, 14.15, 95.14036790187177, 0.707, 0, -0.707], [56, 22, 93, 0.6, 0, -1], [51, 23, 80, 1, 0, -0.5], [30, 22, 69, 0.65, 0, -1], [22, 30, 61, 1, 0, -0.4], [9, 42, 45, 1, 0, 0], [-13, 56, 25, 1, 0, 0], [-14, 62, -4.7, 1, 0, 0], [-14, 46, -4.7, 1, 0, 0], [-5, 40, -10, 0.3, 0, 1], [18.57888136710833, 33, -14, 1, 0, 0], [18.57888136710833, 14, -14, 0.3, 0, 1], [-4, 20, -14, 0, 1, 0], [-11.43, 20.89, -13, 1, 0, 0], [-11.43, 20.89, -22.46, 1, 0, 0]]], ["GRIP", [[89.89547306759923, -1.2, 68.88450514106184, -0.25881904510252074, 0, -0.9659258262890683], [100.52065715677898, -1.2, 66.03749564493411, -0.25881904510252074, 0, -0.9659258262890683], [103, 6, 60, -0.5, 0.5, -1], [96, 10, 57, -0.3, 0.6, -1], [69, 7, 64, -0.259, 0.3, -1], [54, 9, 71, -0.25, 0.4, -1], [46, 20, 66, 0.5, 0.4, -1], [28, 55.187530099105906, 55, 0.3, 0, 1], [2, 55.187530099105906, 24, 1, 0, 0], [-7, 60, 4, 1, 0, 0], [-7, 60, -4.5, 1, 0, 0], [-7, 46, -4.5, 1, 0, 0], [-3, 34, -6, 1, 0, 0], [-5, 16, -7, 1, 0, 0], [-11.43, 15.81, -15, 1, 0, 0], [-11.43, 15.81, -22.46, 1, 0, 0]]]];
function lead_round(p, n=3) = n==0 ? p : lead_round(concat([p[0]],
    [for(i=[1:len(p)-1],u=[.25,.75]) (1-u)*p[i-1]+u*p[i]], [p[len(p)-1]]),n-1);
function xyz(v) = [v.x,v.y,v.z];
function unit_vector(v) = v/norm(v);
function lead_arc(p,i=1,s=0) = i==len(p) ? s : lead_arc(p,i+1,s+norm(xyz(p[i]-p[i-1])));
function lead_tangent(p,i) = unit_vector(xyz(p[min(i+1,len(p)-1)]-p[max(i-1,0)]));
function lead_width(p,i) = let(t=lead_tangent(p,i),w=[p[i][3],p[i][4],p[i][5]])
    unit_vector(w-t*(w*t));
function lead_points(p)=lead_round(p);
function conductor(p,k) = [for(i=[0:len(p)-1]) let(u=min(1,max(0,(i-len(p)+8)/6)))
    xyz(p[i])+k*(1.24+1.30*u*u*(3-2*u))*lead_width(p,i)];
module lead_strand(p,w,k) {
    n=12;
    count=len(p);
    vertices=[for(i=[0:count-1]) let(t=unit_vector(p[min(i+1,count-1)]-p[max(0,i-1)]),
        b=unit_vector(cross(t,w[i])),a=cross(b,t))
        for(j=[0:n-1]) p[i]+.59*(a*cos(360*j/n)+b*sin(360*j/n))];
    faces=concat([for(j=[1:n-2]) [0,j,j+1]], [for(i=[0:count-2],j=[0:n-1])
        let(u=i*n+j,v=i*n+(j+1)%n) each [[u,u+n,v+n],[u,v+n,v]]],
        [for(j=[1:n-2]) let(u=(count-1)*n) [u,u+j+1,u+j]]);
    color(["#713c27","#e83426","#ff9f14"][k+1])
        polyhedron(points=vertices,faces=faces,convexity=6);
}
module sg90_leads(){
    neutral = base_tool=="none" && wrist_tool=="none" && yaw==0 && shoulder==45 && elbow == -60 && upper_length==52 && fore_length==49 &&
        plate==3.6 && horn_height==11.75 && shaft_offset==5.5 && servo_body==[23,12.4,24];
    if((layer=="all" || layer=="cable") && leads!="off"){
        if(!neutral) echo("SG90 leads hidden outside the standard neutral pose.");
        else for(i=[0:min(stage,3)]) {
            route=lead_routes()[i];
            if(leads=="all" || leads==route[0]){
                p=lead_points(route[1]);
                if(lead_report) echo(route[0],p);
                w=[for(j=[0:len(p)-1]) lead_width(p,j)];
                for(k=[-1:1]) lead_strand(conductor(p,k),w,k);

            }
        }
    }
}
module cable_sheath(nodes,r){
    pts=lead_round(nodes);
    for(i=[1:len(pts)-1])hull()
        for(j=[i-1,i])translate(pts[j])sphere(r,$fn=12);
}
module pad_cord(full=false){
    for(i=[0:3],k=[-1:1]){
        x=-8.89+2*k;
        y=.57-i*5.08;
        color(["#713c27","#e83426","#ff9f14"][k+1])
        cable_sheath([[x,y,-21.8],[x,y,-15.5],[x-6,y,-12.7],[-34,y,-9],[-46,(1.5-i)*1.3,-4+k*1.2]],.56);
    }
    color("#262c37")cable_sheath(full ?
        [[-45,0,-4],[-78,0,-4],[-103,65,-40],[-167,90,-44],[-225,68,-44],[-211,17,-28],[-211,-16,-25.6]] :
        [[-45,0,-4],[-78,0,-4]],3);
}
if(part=="system"){
    assembly();
    sg90_leads();
    translate([-211,-65,-case_h])pad_preview();
    pad_cord(true);
}
