for o in s.objects:
 if o.name.startswith(('847 teto','calha fluorescente')):o.hide_render=True
 # Extend only the upper edge in the high-camera render pass.
 if o.type=='MESH' and o.name.startswith(('parede ','divisoria ','847 verga')):
  o.data=o.data.copy()
  for v in o.data.vertices:
   pt=o.matrix_world@v.co
   if pt.z>2.88:
    pt.z=5.15;v.co=o.matrix_world.inverted()@pt
  o.data.update()
