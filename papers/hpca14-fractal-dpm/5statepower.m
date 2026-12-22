-- MIT License
--
-- Copyright (c) 2014 Opeoluwa Matthews, Meng Zhang, Daniel J. Sorin
--
-- Permission is hereby granted, free of charge, to any person obtaining a copy
-- of this software and associated documentation files (the "Software"), to deal
-- in the Software without restriction, including without limitation the rights
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
-- copies of the Software, and to permit persons to whom the Software is
-- furnished to do so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included in all
-- copies or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
-- SOFTWARE.
-- SPDX-License-Identifier: MIT

Const
	N: 3;			-- # leaf nodes.
       
Type

state_t: enum{l,lm,m,mh,h,    l_l,l_lm,l_m,l_mh,l_h,  lm_l,lm_lm,lm_m,lm_mh,lm_h,   m_l,m_lm,m_m,m_mh,m_h,   mh_l,mh_lm,mh_m,mh_mh,mh_h,   h_l,h_lm,h_m,h_mh,h_h,  h_l_,l_h_,h_}; 	
	nodeindex_t: 0..4;
	bool_t: enum{mtrue, mfalse};
	index_t: 0..10;
	childindex_t: 0..1;
	parentindex_t: 0..1;
			
	Node_t: 
    	Record	  
        	  currstate : state_t;
		  reqstate: state_t;
		--reqchildstate: state_t;
		  reqchildindex: nodeindex_t;
					  
		  reqpending: bool_t;	
	          forpending: bool_t;		  
    	end;
    	
	
	
	Nodes_t: Array[nodeindex_t] of Node_t;
	
	
	futurerec_t: Record
			thenode:index_t;
			thelabel:state_t;
		end;


	
      	Net_Req_t: Array[parentindex_t] of Array[childindex_t] of
                 Record
                     reqstate:state_t;
				reqmade: bool_t;
                  end;	

				
			
	Net_For_t: Array[nodeindex_t] of
                Record
		     		forsent:bool_t;
				granted:bool_t;
                 end;
	Net_ForAck_t: Array[parentindex_t] of 
			Record
				foracksent:bool_t;
			end;
			
Var
	
	Nodearray: Nodes_t; 
	Net_Req:Net_Req_t;
	Net_ForAck:Net_ForAck_t;
	Net_For:Net_For_t;
/*
	Procedures
*/

/*
Function int(lab:state_t): index_t;
Begin
        if (lab=l)
        then return 0;
        elsif (lab=m)
        then return 1;
        else
             return 2;
        end;

end;
*/


Function unprime(s:state_t) :state_t;
Begin
	If(s=h_l_)
	then return h_l;
	elsif(s=l_h_)
	then return l_h;
	else
	return s;
	end;

end;

Function hasprime(s:state_t):bool_t;
Begin
	If(s!=unprime(s))
	then return mtrue;
	else
		return mfalse;
	end;
end;


Function makeprime(s:state_t):state_t;
Begin
        If(s=h_l)
        then return h_l_;
        elsif(s=l_h)
        then return l_h_;
	else
	  return s;
        end;


end;


/*
Function resolvestates(s1:state_t ; s2:state_t) : state_t;
Begin
        If (s1=s2)
        Then
                return s1;


        Elsif((int(s1)-int(s2))=1)
        Then
                return s1;

        Elsif((int(s1)-int(s2))= -1)
        Then
                return s2;

        Else
                return m;

        end;
end;
*/

Function getchildindex(n:nodeindex_t): childindex_t;
Begin
	if(n%2=0)
	then return 1;
	else
	   return 0;
	end;
	
end;

 Function mergechildstates(s1:state_t;s2:state_t): state_t;
 Begin

     if(s1=l & s2=l)
      then return l_l;     
      elsif(s1=lm&s2=l)
	then return lm_l;
      elsif(s1=m&s2=l)
      then return m_l;
     elsif(s1=mh&s2=l)
	then return mh_l;
     elsif(s1=h&s2=l)
	then return h_l;


     elsif(s1=l & s2=lm)
      then return l_lm;
      elsif(s1=lm&s2=lm)
        then return lm_lm;
      elsif(s1=m&s2=lm)
      then return m_lm;
     elsif(s1=mh&s2=lm)
        then return mh_lm;
     elsif(s1=h&s2=lm)
        then return h_lm;


     elsif(s1=l & s2=m)
      then return l_m;
      elsif(s1=lm&s2=m)
        then return lm_m;
      elsif(s1=m&s2=m)
      then return m_m;
     elsif(s1=mh&s2=m)
        then return mh_m;
     elsif(s1=h&s2=m)
        then return h_m

     elsif(s1=l & s2=mh)
      then return l_mh;
      elsif(s1=lm&s2=mh)
        then return lm_mh;
      elsif(s1=m&s2=mh)
      then return m_mh;
     elsif(s1=mh&s2=mh)
        then return mh_mh;
     elsif(s1=h&s2=mh)
        then return h_mh;


     elsif(s1=l & s2=h)
      then return l_h;
      elsif(s1=lm&s2=h)
        then return lm_h;
      elsif(s1=m&s2=h)
      then return m_h;
     elsif(s1=mh&s2=h)
        then return mh_h;
     elsif(s1=h&s2=h)
        then return h_h;
     end;
 
end;


 Function getchildstate(s1:state_t; c:childindex_t): state_t;
 Var s:state_t;
 Begin
         s:=unprime(s1);
         if(c=0)
         then
                 if (s=l_l|s=l_lm|s=l_m|s=l_mh|s=l_h)
                 then return l;
		 elsif(s=lm_l|s=lm_lm|s=lm_m|s=lm_mh|s=lm_h)
                 then return lm;
                 elsif(s=m_l|s=m_lm|s=m_m|s=m_mh|s=m_h)
                 then return m;
		 elsif(s=mh_l|s=mh_lm|s=mh_m|s=mh_mh|s=mh_h)
                 then return mh;
                 elsif(s=h_l|s=h_lm|s=h_m|s=h_mh|s=h_h)
                 then return h;
                 end;
 
         end;
         if (c=1)
         then
                 if (s=l_l|s=lm_l|s=m_l|s=mh_l|s=h_l)
                 then return l;
		 elsif(s=l_lm|s=lm_lm|s=m_lm|s=mh_lm|s=h_lm)
                 then return lm;
                 elsif(s=l_m|s=lm_m|s=m_m|s=mh_m|s=h_m)
                 then return m;
		 elsif(s=l_mh|s=lm_mh|s=m_mh|s=mh_mh|s=h_mh)
                 then return mh;
                 elsif(s=l_h|s=lm_h|s=m_h|s=mh_h|s=h_h)
                 then return h;
                 end;
         end;
 end;

Function hashigh(s:state_t) : bool_t;
Begin
        if(getchildstate(s,0)=h|getchildstate(s,1)=h)
               then return mtrue;
        else
                return mfalse;
        end;
end;


Function Spec(current_s: state_t; requested_s:state_t;authorized:bool_t): state_t;
Begin
	if (authorized=mfalse)
	then return current_s;
	
	else
		return requested_s;
	end;
end;



Function aggr(astate:state_t) : state_t; --takes in an impstate, returns a spec state
Var s:state_t;

Begin
	
	s:=unprime(astate);
	if(s=l_l)
	then return l;
	elsif(s=lm_lm|s=lm_l|s=l_lm|s=l_m|s=m_l)
	then return lm;
	elsif(s=m_m|s=lm_mh|s=mh_lm|s=mh_l|s=l_mh|s=h_l|s=l_h|s=lm_m|s=m_lm)
	then return m;
	elsif(s=lm_h|s=h_lm|s=m_mh|s=mh_m|s=m_h|s=h_m|s=mh_mh)
	then return mh;
	elsif(s=mh_h|s=h_mh|s=h_h)
	then return h;
	end;
end;


Function Spec_u(current_s: state_t; requested_s:state_t;authorized1:bool_t;authorized0:bool_t): state_t;

Begin
	
         if (authorized1=mtrue|authorized0=mtrue)
         then return requested_s;
 
         else
                 return current_s;
         end;
end;

Function aggr_u(s1:state_t; s2:state_t) : state_t; --takes in an impstate, returns a spec state
 Var s:state_t;
 
 Begin
	 
         
s:=mergechildstates(getchildstate(s1,1),getchildstate(s2,1));
 	 if(hasprime(s2)=mtrue&getchildstate(s2,1)=h)
	   then return aggr(s);
	     	          
 	 elsif(hasprime(s1)=mtrue&getchildstate(s1,1)=h)
	    then return h_;
 	
         elsif(s=h_l)
            then return h;
         
	 elsif(s=h_h)
         then return h_;
               
         else
                 return aggr(s);
         end;
end;

Function getsibling(n: nodeindex_t): nodeindex_t;
Begin
  if (n=1)
  then return 2;

  elsif (n=2)
	then	return 1;
  elsif(n=3)
	then return 4;
  elsif (n=4)
	then return 3;
  else
	return n   
   end;
end;



Function getparent(n: nodeindex_t) : nodeindex_t;
Begin
	if (n=1|n=2)
	then return 0;
	elsif (n=3|n=4)
	then return 1;
	else return 0;
	end;
end;

Function getchildnode(n: nodeindex_t; c: childindex_t): nodeindex_t;
Begin
  if (c=0)
   then 
	if(n=0)
	then
	return 1;
	elsif(n=1)
	then return 3;
	else
	return n;
	end; 
   end;
   if (c=1)
    then
	  if(n=0)
        then
        return 2;
        elsif(n=1)
        then return 4;
        else
        return n;
        end;
  end;
end;

Function getrequestindex(n:nodeindex_t) :nodeindex_t;
Begin
	for i: 1..4 do
	if Net_Req[n][i].reqmade=mtrue
	then return i;
	end;
	
	end;
	return 0;
end;

Procedure reqpower(src: nodeindex_t; destination: nodeindex_t;  power: state_t);
Begin
	 Net_Req[destination][src].reqstate:=power;
	 Net_Req[destination][src].reqmade:=mtrue;

         Nodearray[getchildnode(destination,src)].reqpending:=mtrue;	
end;

Procedure forpower(src:nodeindex_t; destination: nodeindex_t;  permitted: bool_t);
Begin
	Net_For[destination].granted:=permitted;
	Net_For[destination].forsent:=mtrue;
        Nodearray[src].forpending:=mtrue;

end;

Function getother(n:childindex_t):childindex_t;
Begin
	if(n=0)
	then return 1;
	else
	return 0;
	end;
end;

Function getotherchildstate(dest:nodeindex_t;src:childindex_t) : state_t ;
Begin
	return getchildstate(Nodearray[dest].currstate,getother(src));
end;





Function isleaf(n:nodeindex_t):bool_t;
Begin
	if(n=2|n=3|n=4)
		then return mtrue;
	else
		return mfalse;
	end; 
end;



/*
	Rules
*/


--executed only by basic nodes
Ruleset n : 2..4 Do  

	Rule "spontaneously req l"
	 Nodearray[n].reqpending=mfalse & Net_Req[getparent(n)][getchildindex(n)].reqmade=mfalse & Nodearray[n].currstate!=l

 	==>
		
	Begin  
                Nodearray[n].reqstate:=l;
		reqpower(getchildindex(n),getparent(n),l);
		
	end;	
	
	Rule "spontaneously req lm"
                Nodearray[n].reqpending=mfalse & Net_Req[getparent(n)][getchildindex(n)].reqmade=mfalse &
Nodearray[n].currstate!=lm

        ==>

        Begin
                Nodearray[n].reqstate:=lm;
                reqpower(getchildindex(n),getparent(n),lm);

        end;	
	Rule "spontaneously req m"
		Nodearray[n].reqpending=mfalse & Net_Req[getparent(n)][getchildindex(n)].reqmade=mfalse & Nodearray[n].currstate!=m

 	==>
		
	Begin
		Nodearray[n].reqstate:=m;
		reqpower(getchildindex(n),getparent(n),m);

	end;
	
        Rule "spontaneously req mh"
                Nodearray[n].reqpending=mfalse & Net_Req[getparent(n)][getchildindex(n)].reqmade=mfalse &
Nodearray[n].currstate!=mh

        ==>

        Begin
                Nodearray[n].reqstate:=mh;
                reqpower(getchildindex(n),getparent(n),mh);

        end;
	Rule "spontaneously req h"
	 Nodearray[n].reqpending=mfalse & Net_Req[getparent(n)][getchildindex(n)].reqmade=mfalse & Nodearray[n].currstate!=h

 	==>
		
	Begin
 		Nodearray[n].reqstate:=h;
		reqpower(getchildindex(n),getparent(n),h);
	end;
end;

--executed by parent nodes
Ruleset dest : parentindex_t Do
Ruleset src : childindex_t Do

        Rule "Process Requests"
        Net_Req[dest][src].reqmade=mtrue & Nodearray[dest].reqpending=mfalse & !(Nodearray[dest].forpending=mtrue)
        ==>
	Var prevstate1:state_t;
	Var reqgranted1:bool_t;
	Var prevstate0:state_t;
	Var reqgranted0:bool_t;
	Var formerstate:state_t;
	Var mergedreqfuture:state_t;
	Begin	
	formerstate:=Nodearray[dest].currstate;
	Net_Req[dest][src].reqmade:=mfalse; /*send a "request received" acknowledgement to child, so it
stops perpetually sending requests*/
	Nodearray[dest].reqchildindex:=src;
	prevstate1:=Nodearray[1].currstate;
	prevstate0:=Nodearray[0].currstate;
	reqgranted0:=mfalse;
	reqgranted1:=mfalse;
	if(src=0)
	then mergedreqfuture:=mergechildstates(Net_Req[dest][src].reqstate,getotherchildstate(dest,src));
	else
		mergedreqfuture:=mergechildstates(getotherchildstate(dest,src),Net_Req[dest][src].reqstate);
	end;
		if(hasprime(Nodearray[dest].currstate)=mtrue &Net_Req[dest][src].reqstate=mh & getotherchildstate(dest,src)=h)
			then forpower(dest, getchildnode(dest,Nodearray[dest].reqchildindex),mfalse);
					
		elsif(aggr(Nodearray[dest].currstate)=aggr(mergedreqfuture) & !(getotherchildstate(dest,src)=h & Net_Req[dest][src].reqstate=h))
			then 
				
                                Nodearray[dest].currstate:=mergedreqfuture;                                   
				
				forpower(dest,getchildnode(dest,Nodearray[dest].reqchildindex),mtrue);
				if(dest=1)
	                      	then reqgranted1:=mtrue;
				end;
				if(dest=0)
				then reqgranted0:=mtrue;
				end;  	            
		elsif(dest!=0 & !(getotherchildstate(dest,src)=h & Net_Req[dest][src].reqstate=h) )
			then 
				   Nodearray[dest].reqstate:=mergedreqfuture; 
				   reqpower(getchildindex(dest),getparent(dest),aggr(Nodearray[dest].reqstate));

		elsif(dest=0 & !(getotherchildstate(dest,src)=h & Net_Req[dest][src].reqstate=h)) --rootnode here
							
				then
				 
                                Nodearray[dest].currstate:=mergedreqfuture;                                   
			          reqgranted0:=mtrue;
				  forpower(dest, getchildnode(dest,Nodearray[dest].reqchildindex),mtrue);

		      
		else
			forpower(dest, getchildnode(dest,Nodearray[dest].reqchildindex),mfalse); 
		end;
		
		Assert Spec(aggr(prevstate1),aggr(mergedreqfuture),reqgranted1)=aggr(Nodearray[1].currstate);		
		Assert(!(hasprime(formerstate)=mtrue&(Nodearray[dest].currstate=mh_h|Nodearray[dest].currstate=h_mh)));
		if (dest=1)
			then 
                
                       Assert  Spec_u(aggr_u(prevstate1,prevstate0),aggr_u(mergedreqfuture,Nodearray[0].currstate),reqgranted1,reqgranted0)=aggr_u(Nodearray[1].currstate,Nodearray[0].currstate);
               elsif(dest =0)
               then 	
                      Assert  Spec_u(aggr_u(prevstate1,prevstate0),aggr_u(Nodearray[1].currstate,mergedreqfuture),reqgranted1,reqgranted0)=aggr_u(Nodearray[1].currstate,Nodearray[0].currstate);
	      end;
		
	end;				
		
end;
end;

Ruleset n : parentindex_t Do

        Rule "deny mh at *h*"
                (Nodearray[n].currstate=h_l|Nodearray[n].currstate=l_h) 
	
        ==>
        Var prevstate1:state_t;
        var prevstate0:state_t;
	Var mergedreqfuture:state_t;
        Begin
	mergedreqfuture:=makeprime(Nodearray[n].currstate);
        prevstate1:=Nodearray[1].currstate;
        prevstate0:=Nodearray[0].currstate;
		Nodearray[n].currstate:=makeprime(Nodearray[n].currstate);		
                if (n=1)
                        then

                       Assert Spec_u(aggr_u(prevstate1,prevstate0),aggr_u(mergedreqfuture,Nodearray[0].currstate),mtrue,mtrue)=aggr_u(Nodearray[1].currstate,Nodearray[0].currstate);
               elsif(n =0)
                        then
                       Assert Spec_u(aggr_u(prevstate1,prevstate0),aggr_u(Nodearray[1].currstate,mergedreqfuture),mtrue,mtrue)=aggr_u(Nodearray[1].currstate,Nodearray[0].currstate);
                end;

        end;
	
	Rule "permit m at *h*"
		hasprime(Nodearray[n].currstate)=mtrue
	==>	
        Var prevstate1:state_t;
        var prevstate0:state_t;
        Var mergedreqfuture:state_t;

        Begin
        mergedreqfuture:=unprime(Nodearray[n].currstate);
        prevstate1:=Nodearray[1].currstate;
        prevstate0:=Nodearray[0].currstate;

		Nodearray[n].currstate:=unprime(Nodearray[n].currstate);

                    if (n=1)
                        then
                        Assert Spec_u(aggr_u(prevstate1,prevstate0),aggr_u(mergedreqfuture,Nodearray[0].currstate),mtrue,mtrue)=aggr_u(Nodearray[1].currstate,Nodearray[0].currstate);
                    elsif(n=0)
                       then
                       Assert Spec_u(aggr_u(prevstate1,prevstate0),aggr_u(Nodearray[1].currstate,mergedreqfuture),mtrue,mtrue)=aggr_u(Nodearray[1].currstate,Nodearray[0].currstate);
                end;

	end;
end;


Ruleset n : 1..4 Do

 	Rule "Receive Forwarded power"
		Net_For[n].forsent=mtrue 
	==>	
	Var prevstate:state_t;
        Var reqgranted:bool_t;
	
	Begin
		
		reqgranted:=mfalse;
		prevstate:=Nodearray[1].currstate;
		if (isleaf(n)=mtrue & Net_For[n].granted=mtrue)
			then Nodearray[n].currstate:=Nodearray[n].reqstate;
		
		elsif(isleaf(n)=mfalse & Net_For[n].granted=mtrue)
		     then 
			Nodearray[n].currstate:=Nodearray[n].reqstate;
			if (n=1)
                            then reqgranted:=mtrue;
                        end;
		     forpower(n,getchildnode(n,Nodearray[n].reqchildindex),mtrue);
		elsif(isleaf(n)=mfalse & Net_For[n].granted=mfalse)
		     then forpower(n,getchildnode(n,Nodearray[n].reqchildindex),mfalse);
	
	        end;	 
	
		Nodearray[n].reqpending:=mfalse;
		Net_For[n].forsent:=mfalse;
		Net_ForAck[getparent(n)].foracksent:=mtrue;

		
                if(n=1)
                then 
			Assert Spec(aggr(prevstate),aggr(Nodearray[1].reqstate),reqgranted)= aggr(Nodearray[1].currstate);
		       Assert Spec_u(aggr_u(prevstate,Nodearray[0].currstate),aggr_u(Nodearray[1].reqstate,Nodearray[0].currstate),reqgranted,reqgranted)=aggr_u(Nodearray[1].currstate,Nodearray[0].currstate);
                end; 
	 end;
	
end;

Ruleset n : parentindex_t Do

        Rule "Receive Forward Acknowledge"
                Net_ForAck[n].foracksent=mtrue
        ==>
        Begin
		Net_ForAck[n].foracksent:=mfalse;
		Nodearray[n].forpending:=mfalse;
		
        end;

end;


/*
	Startstate and invariant
*/

Startstate
begin
	
	For n : nodeindex_t Do
		
		if(!(n=0|n=1))
		   then	
			Nodearray[n].currstate:=l;
			

		else
		   Nodearray[n].currstate:=l_l;
                    Nodearray[n].forpending:=mfalse;
                    Net_ForAck[n].foracksent:=mfalse;
		    For m: childindex_t Do

		       Net_Req[n][m].reqmade:=mfalse;
			Net_Req[n][m].reqstate:=l;
        	    end;
		end;
		

		Nodearray[n].reqpending:=mfalse;
				
				

		Net_For[n].forsent:=mfalse;
		Net_For[n].granted:=mfalse;
	end;
	
end;

Invariant	
		
    	 !(((aggr(Nodearray[1].currstate)=h)&(Nodearray[2].currstate=h))|((Nodearray[3].currstate=h)&(Nodearray[4].currstate=h)))
