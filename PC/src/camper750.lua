local V={}
function V.walkable()end
function V.height()return 0 end
function V.enemyBlocked()return false end
function V.enemyGoal(x,y)return x,y end
function V.shot()end
function V.install()end
return V
