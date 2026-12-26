extends RefCounted
## A route is an ellipse on uninterrupted dry ground. The sign of its last
## component selects the patrol direction. A character may go around or jump.
const ROUTES={
    "Main":[["acorn",-26.65,-1.4,1.7,.81],["bee",14.15,24.83,1.45,-.91]],
    "ForestTrail":[["bee",23.65,15.12,1.31,.83],["acorn",-21.65,15.76,1.64,-.97]],
    "Windward":[["bee",15.28,11.29,1.92,.98],["fox",-18.07,-21.87,1.58,-.81]],
    "Tidevault":[["crab",7.7,12.34,1.26,.92],["fox",11.73,-15.48,1.55,-1.31]],
    "Harbor":[["crab",13.72,.22,1.41,-.94],["bee",-22.7,-5.46,1.26,.86]],
    "Ridge":[["fox",15.89,6.6,1.99,1.09],["crab",-13.71,2.43,1.71,-.94]]
}
const SPECIES={
    "acorn":{"name":"果壳骑士","short":"骑士","hp":303,"guard":2,"weak":[1,2],"gold":25,
        "hits":[["叶枪突刺",18],["橡果飞掷",22],["翠盾反震",29]],"tint":"a0da54"},
    "bee":{"name":"霞翅蜂","short":"霞蜂","hp":337,"guard":3,"weak":[0,7],"gold":29,
        "hits":[["流霞针",22],["振翅",17],["蜜雨连针",34]],"tint":"ffb346"},
    "crab":{"name":"潮钳寄蟹","short":"寄蟹","hp":392,"guard":3,"weak":[0,2,7],"gold":34,
        "hits":[["泡沫潮",21],["螺旋猛钳",27],["浪花回旋",36]],"tint":"55ece4"},
    "fox":{"name":"霜尾雪狐","short":"雪狐","hp":442,"guard":3,"weak":[1,7],"gold":40,
        "hits":[["霜星",26],["雪尾环舞",28],["冰镜折光",42]],"tint":"97d3ff"}
}
static func path_point(route:Array,theta:float)->Vector3:
    return Vector3(route[1]+route[3]*cos(theta),0,route[2]+route[4]*sin(theta))
