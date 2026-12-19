// Decode original plates to RGB for the PC cartridge compiler.
#include <png.h>
#include <stdio.h>
#include <stdlib.h>
int main(int argc,char **argv){
 png_image im={.version=PNG_IMAGE_VERSION};
 if(argc!=2||!png_image_begin_read_from_file(&im,argv[1]))return 1;
 im.format=PNG_FORMAT_RGB;
 unsigned char *p=malloc(PNG_IMAGE_SIZE(im));
 if(!p||!png_image_finish_read(&im,NULL,p,0,NULL))return 2;
 for(int y=0;y<270;y++)for(int x=0;x<480;x++)for(int c=0;c<3;c++){
 int n=0,total=0;
 for(int j=y*im.height/270;j<(y+1)*im.height/270;j++)
 for(int i=x*im.width/480;i<(x+1)*im.width/480;i++){n++;total+=p[(j*im.width+i)*3+c];}
 putchar(total/n);
 }
 free(p);
}
