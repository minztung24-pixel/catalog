return [=[
<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">
<Meta name="ExplicitAutoJoints">true</Meta>
<External>null</External>
<External>nil</External>
<Item class="Model" referent="RBX1">
<Properties>
<token name="ModelStreamingMode">2</token>
<string name="Name">Triple Dark Blade</string>
</Properties>
<Item class="Folder" referent="RBX2">
<Properties>
<string name="Name">Left</string>
</Properties>
<Item class="Part" referent="RBX3">
<Properties>
<token name="BottomSurface">0</token>
<CoordinateFrame name="CFrame">
<X>3334.278808593750</X>
<Y>84.294357299805</Y>
<Z>1060.664306640625</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<Color3 name="Color">
<R>0.388235300779</R>
<G>0.372549027205</G>
<B>0.384313732386</B>
</Color3>
<bool name="EnableFluidForces">false</bool>
<bool name="Massless">true</bool>
<string name="Name">Handle</string>
<float name="Reflectance">0.400000005960</float>
<Vector3 name="Size">
<X>0.979999899864</X>
<Y>0.800000011921</Y>
<Z>1.270001530647</Z>
</Vector3>
<token name="TopSurface">0</token>
<float name="Transparency">1.000000000000</float>
</Properties>
<Item class="Attachment" referent="RBX4">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.361816406250</X>
<Y>0.081054687500</Y>
<Z>7.412231445312</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Attachment1</string>
</Properties>
</Item>
<Item class="Attachment" referent="RBX5">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000000000</X>
<Y>0.081000000238</Y>
<Z>1.814000010490</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Attachment0</string>
</Properties>
</Item>
<Item class="Trail" referent="RBX6">
<Properties>
<Ref name="Attachment0">RBX5</Ref>
<Ref name="Attachment1">RBX4</Ref>
<ColorSequence name="Color">0 0.0980392 1 0 0 1 0.0980392 1 0 0 </ColorSequence>
<bool name="Enabled">false</bool>
<float name="Lifetime">0.065999999642</float>
<float name="LightEmission">0.300000011921</float>
<NumberSequence name="Transparency">0 0.5 0 1 1 0 </NumberSequence>
<NumberSequence name="WidthScale">0 1 0 0.666667 1 0 1 0.666667 0 </NumberSequence>
</Properties>
</Item>
<Item class="Attachment" referent="RBX7">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.361816406250</X>
<Y>0.081054687500</Y>
<Z>7.745564937592</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Attachment3</string>
</Properties>
</Item>
<Item class="Trail" referent="RBX8">
<Properties>
<Ref name="Attachment0">RBX7</Ref>
<Ref name="Attachment1">RBX4</Ref>
<float name="Brightness">3.000000000000</float>
<ColorSequence name="Color">0 0.0980392 1 0 0 1 0.0980392 1 0 0 </ColorSequence>
<bool name="Enabled">false</bool>
<bool name="FaceCamera">true</bool>
<float name="Lifetime">0.065999999642</float>
<string name="Name">TrailTop</string>
<NumberSequence name="Transparency">0 0 0 1 0 0 </NumberSequence>
<NumberSequence name="WidthScale">0 1 0 1 0 0 </NumberSequence>
</Properties>
</Item>
<Item class="Weld" referent="RBX9">
<Properties>
<CoordinateFrame name="C0">
<X>0.725341796875</X>
<Y>0.078491210938</Y>
<Z>4.771789550781</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX3</Ref>
<Ref name="Part1">RBX10</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX11">
<Properties>
<CoordinateFrame name="C0">
<X>-0.010253906250</X>
<Y>0.078491210938</Y>
<Z>1.017799377441</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX3</Ref>
<Ref name="Part1">RBX12</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX13">
<Properties>
<CoordinateFrame name="C0">
<X>-0.010253906250</X>
<Y>0.078491210938</Y>
<Z>1.180595397949</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX3</Ref>
<Ref name="Part1">RBX14</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX15">
<Properties>
<CoordinateFrame name="C0">
<X>-0.010253906250</X>
<Y>0.078491210938</Y>
<Z>1.177238464355</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX3</Ref>
<Ref name="Part1">RBX16</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX17">
<Properties>
<CoordinateFrame name="C0">
<X>-0.018066406250</X>
<Y>0.078491210938</Y>
<Z>2.336738586426</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX3</Ref>
<Ref name="Part1">RBX18</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX19">
<Properties>
<CoordinateFrame name="C0">
<X>0.622558593750</X>
<Y>0.078491210938</Y>
<Z>0.208061218262</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX3</Ref>
<Ref name="Part1">RBX20</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX21">
<Properties>
<CoordinateFrame name="C0">
<X>0.206787109375</X>
<Y>0.078491210938</Y>
<Z>4.372184753418</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX3</Ref>
<Ref name="Part1">RBX22</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX23">
<Properties>
<CoordinateFrame name="C0">
<X>0.008544921875</X>
<Y>0.078491210938</Y>
<Z>2.977256774902</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX3</Ref>
<Ref name="Part1">RBX24</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX25">
<Properties>
<CoordinateFrame name="C0">
<X>0.125244140625</X>
<Y>0.078491210938</Y>
<Z>4.456687927246</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX3</Ref>
<Ref name="Part1">RBX26</Ref>
</Properties>
</Item>
</Item>
<Item class="Model" referent="RBX27">
<Properties>
<string name="Name">Hidden</string>
<Ref name="PrimaryPart">RBX10</Ref>
</Properties>
<Item class="MeshPart" referent="RBX10">
<Properties>
<CoordinateFrame name="CFrame">
<X>3333.553466796875</X>
<Y>89.066146850586</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<bool name="DoubleSided">true</bool>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>2.106202602386</X>
<Y>3.764638900757</Y>
<Z>0.099380582571</Z>
</Vector3>
<bool name="Massless">true</bool>
<Content name="MeshId"><url>rbxassetid://14892699210</url></Content>
<string name="Name">Plane.001</string>
<SharedString name="PhysicalConfigData">OUZEOEVGREQwNTBEQ0ZGRg==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.735639631748</X>
<Y>-1.628692746162</Y>
<Z>0.000000076126</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>2.690021038055</X>
<Y>4.808159351349</Y>
<Z>0.126927897334</Z>
</Vector3>
</Properties>
<Item class="SurfaceAppearance" referent="RBX28">
<Properties>
<Content name="ColorMap"><url>rbxassetid://14892699277</url></Content>
<Content name="MetalnessMap"><url>rbxassetid://14892699195</url></Content>
<Content name="RoughnessMap"><url>rbxassetid://14892699198</url></Content>
<Content name="TexturePack"><url>rbxassetid://14892699350</url></Content>
</Properties>
</Item>
<Item class="Bone" referent="RBX29">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.735639631748</X>
<Y>-1.628692746162</Y>
<Z>0.000000076126</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
</Properties>
</Item>
<Item class="Bone" referent="RBX30">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.309770852327</X>
<Y>-2.017639398575</Y>
<Z>0.000000011142</Z>
<R00>0.000000000000</R00>
<R01>-1.000000000000</R01>
<R02>0.000000000000</R02>
<R10>1.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.002</string>
</Properties>
<Item class="Bone" referent="RBX31">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000076126</X>
<Y>0.227138221264</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.008</string>
</Properties>
<Item class="Bone" referent="RBX32">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.227138161659</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.007</string>
</Properties>
<Item class="Bone" referent="RBX33">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.227138295770</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.006</string>
</Properties>
<Item class="Bone" referent="RBX34">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.227138221264</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.005</string>
</Properties>
<Item class="Bone" referent="RBX35">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000038063</X>
<Y>0.227138072252</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.004</string>
</Properties>
<Item class="Bone" referent="RBX36">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.227138370275</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.003</string>
</Properties>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
<Item class="Folder" referent="RBX37">
<Properties>
<string name="Name">InitialPoses</string>
</Properties>
</Item>
<Item class="AnimationController" referent="RBX38">
<Properties>
</Properties>
</Item>
</Item>
<Item class="Model" referent="RBX39">
<Properties>
<string name="Name">DarkBlade</string>
<Ref name="PrimaryPart">RBX40</Ref>
</Properties>
<Item class="MeshPart" referent="RBX12">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.289062500000</X>
<Y>85.312156677246</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.972549021244</R>
<G>0.850980401039</G>
<B>0.427450984716</B>
</Color3>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>2.252289772034</X>
<Y>3.205358743668</Y>
<Z>0.279987037182</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">1088</token>
<Content name="MeshId"><url>rbxassetid://14892681677</url></Content>
<string name="Name">gold.002</string>
<SharedString name="PhysicalConfigData">QkI5OUI5QzQwNzhENkJBMA==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.000000000000</X>
<Y>2.125293731689</Y>
<Z>0.000000314022</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>2.876602172852</X>
<Y>4.093852519989</Y>
<Z>0.357596665621</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX41">
<Properties>
<CoordinateFrame name="C0">
<X>0.000000000000</X>
<Y>-2.125293731689</Y>
<Z>-0.000000314022</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">gold.002Motor6D</string>
<Ref name="Part0">RBX40</Ref>
<Ref name="Part1">RBX12</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX14">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.289062500000</X>
<Y>85.474952697754</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.160784319043</R>
<G>0.254901975393</G>
<B>0.317647069693</B>
</Color3>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>0.738909244537</X>
<Y>0.028423666954</Y>
<Z>0.095488116145</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">272</token>
<Content name="MeshId"><url>rbxassetid://14892681641</url></Content>
<string name="Name">gen stone.001</string>
<SharedString name="PhysicalConfigData">NkVDQzAxMkIyNUQ4M0U0MQ==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.000000000000</X>
<Y>1.962501406670</Y>
<Z>0.000000318780</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>0.943727612495</X>
<Y>0.036302428693</Y>
<Z>0.121956482530</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX42">
<Properties>
<CoordinateFrame name="C0">
<X>0.000000000000</X>
<Y>-1.962501406670</Y>
<Z>-0.000000318780</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">gen stone.001Motor6D</string>
<Ref name="Part0">RBX40</Ref>
<Ref name="Part1">RBX14</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX16">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.289062500000</X>
<Y>85.471595764160</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.321568638086</R>
<G>0.486274510622</G>
<B>0.682352960110</B>
</Color3>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>0.127594083548</X>
<Y>0.127594232559</Y>
<Z>0.283168911934</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">288</token>
<Content name="MeshId"><url>rbxassetid://14892681654</url></Content>
<string name="Name">X_Runa.004</string>
<SharedString name="PhysicalConfigData">NDQzRTU0MEM2RDVCRUQ3OA==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.000000014274</X>
<Y>1.965856432915</Y>
<Z>0.000000314022</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>0.162961900234</X>
<Y>0.162962093949</Y>
<Z>0.361660540104</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX43">
<Properties>
<CoordinateFrame name="C0">
<X>-0.000000014274</X>
<Y>-1.965856432915</Y>
<Z>-0.000000314022</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">X_Runa.004Motor6D</string>
<Ref name="Part0">RBX40</Ref>
<Ref name="Part1">RBX16</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX18">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.296875000000</X>
<Y>86.631095886230</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.972549021244</R>
<G>0.850980401039</G>
<B>0.427450984716</B>
</Color3>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>0.770794570446</X>
<Y>0.546346902847</Y>
<Z>0.091825395823</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">1088</token>
<Content name="MeshId"><url>rbxassetid://14892681657</url></Content>
<string name="Name">stage 2 gold.001</string>
<SharedString name="PhysicalConfigData">NDZDMjNDOEMyNDAzOUM2RA==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>-0.007845479064</X>
<Y>0.806358098984</Y>
<Z>0.000000171285</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>0.984451174736</X>
<Y>0.697788834572</Y>
<Z>0.117278486490</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX44">
<Properties>
<CoordinateFrame name="C0">
<X>0.007845479064</X>
<Y>-0.806358098984</Y>
<Z>-0.000000171285</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">stage 2 gold.001Motor6D</string>
<Ref name="Part0">RBX40</Ref>
<Ref name="Part1">RBX18</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX20">
<Properties>
<CoordinateFrame name="CFrame">
<X>3333.656250000000</X>
<Y>84.502418518066</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<bool name="DoubleSided">true</bool>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>1.202444076538</X>
<Y>0.876887917519</Y>
<Z>0.176184043288</Z>
</Vector3>
<bool name="Massless">true</bool>
<Content name="MeshId"><url>rbxassetid://14892681660</url></Content>
<string name="Name">Handle.001</string>
<SharedString name="PhysicalConfigData">OEExNEQxMDFGMEVFRTQ4Rg==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.632851421833</X>
<Y>2.935036659241</Y>
<Z>0.000000485306</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>1.535749673843</X>
<Y>1.119952559471</Y>
<Z>0.225020512938</Z>
</Vector3>
</Properties>
<Item class="SurfaceAppearance" referent="RBX45">
<Properties>
<Content name="ColorMap"><url>rbxassetid://14892681832</url></Content>
<Content name="MetalnessMap"><url>rbxassetid://14892681659</url></Content>
<Content name="RoughnessMap"><url>rbxassetid://14892681680</url></Content>
<Content name="TexturePack"><url>rbxassetid://14892681903</url></Content>
</Properties>
</Item>
<Item class="Motor6D" referent="RBX46">
<Properties>
<CoordinateFrame name="C0">
<X>-0.632851421833</X>
<Y>-2.935036659241</Y>
<Z>-0.000000485306</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">Handle.001Motor6D</string>
<Ref name="Part0">RBX40</Ref>
<Ref name="Part1">RBX20</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX22">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.072021484375</X>
<Y>88.666542053223</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.098039217293</R>
<G>0.152941182256</G>
<B>0.192156866193</B>
</Color3>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>1.063193321228</X>
<Y>4.886424064636</Y>
<Z>0.060299780220</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">272</token>
<Content name="MeshId"><url>rbxassetid://14892681705</url></Content>
<string name="Name">Blade.006</string>
<SharedString name="PhysicalConfigData">RDMzODE3QzEwN0FDOTMzNw==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.216958716512</X>
<Y>-1.229091286659</Y>
<Z>-0.000000197453</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>1.357900023460</X>
<Y>6.240892410278</Y>
<Z>0.077014282346</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX47">
<Properties>
<CoordinateFrame name="C0">
<X>-0.216958716512</X>
<Y>1.229091286659</Y>
<Z>0.000000197453</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">Blade.006Motor6D</string>
<Ref name="Part0">RBX40</Ref>
<Ref name="Part1">RBX22</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX24">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.270263671875</X>
<Y>87.271614074707</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.160784319043</R>
<G>0.254901975393</G>
<B>0.317647069693</B>
</Color3>
<bool name="DoubleSided">true</bool>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>0.590036869049</X>
<Y>5.944418907166</Y>
<Z>0.121931344271</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">272</token>
<Content name="MeshId"><url>rbxassetid://14892681748</url></Content>
<string name="Name">Runes neon.001</string>
<SharedString name="PhysicalConfigData">QjkwMzFDNTlFMDVDMDgxRg==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.018870094791</X>
<Y>0.165842100978</Y>
<Z>0.000000609012</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>0.753589212894</X>
<Y>7.592153072357</Y>
<Z>0.155729502439</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX48">
<Properties>
<CoordinateFrame name="C0">
<X>-0.018870094791</X>
<Y>-0.165842100978</Y>
<Z>-0.000000609012</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">Runes neon.001Motor6D</string>
<Ref name="Part0">RBX40</Ref>
<Ref name="Part1">RBX24</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX26">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.153564453125</X>
<Y>88.751045227051</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.160784319043</R>
<G>0.254901975393</G>
<B>0.317647069693</B>
</Color3>
<bool name="DoubleSided">true</bool>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>1.190712690353</X>
<Y>4.754102706909</Y>
<Z>0.060299754143</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">272</token>
<Content name="MeshId"><url>rbxassetid://14892681684</url></Content>
<string name="Name">Blade.007</string>
<SharedString name="PhysicalConfigData">NkUxNEYxNUI3MTEyMjVBRQ==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.135525465012</X>
<Y>-1.313591122627</Y>
<Z>-0.000000211727</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>1.520766615868</X>
<Y>6.071893692017</Y>
<Z>0.077014245093</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX49">
<Properties>
<CoordinateFrame name="C0">
<X>-0.135525465012</X>
<Y>1.313591122627</Y>
<Z>0.000000211727</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">Blade.007Motor6D</string>
<Ref name="Part0">RBX40</Ref>
<Ref name="Part1">RBX26</Ref>
</Properties>
</Item>
</Item>
<Item class="Folder" referent="RBX50">
<Properties>
<string name="Name">InitialPoses</string>
</Properties>
</Item>
<Item class="AnimationController" referent="RBX51">
<Properties>
</Properties>
</Item>
<Item class="Part" referent="RBX40">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.289062500000</X>
<Y>87.437454223633</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<bool name="Massless">true</bool>
<string name="Name">RootPart</string>
<Vector3 name="Size">
<X>1.000000000000</X>
<Y>1.000000000000</Y>
<Z>1.000000000000</Z>
</Vector3>
<float name="Transparency">1.000000000000</float>
</Properties>
<Item class="Bone" referent="RBX52">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>-2.786742687225</Y>
<Z>-0.000000454018</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
</Properties>
<Item class="Bone" referent="RBX53">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000000000</X>
<Y>0.906219542027</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.002</string>
</Properties>
</Item>
<Item class="Bone" referent="RBX54">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.395011544228</X>
<Y>0.883789420128</Y>
<Z>-0.000000091164</Z>
<R00>0.892681062222</R00>
<R01>-0.450688928366</R01>
<R02>0.000000000000</R02>
<R10>0.450688928366</R10>
<R11>0.892681062222</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.L</string>
</Properties>
<Item class="Bone" referent="RBX55">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000152253</X>
<Y>0.333109617233</Y>
<Z>-0.000000000000</Z>
<R00>0.918292582035</R00>
<R01>-0.395902395248</R01>
<R02>0.000000000000</R02>
<R10>0.395902395248</R10>
<R11>0.918292582035</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.L.001</string>
</Properties>
<Item class="Bone" referent="RBX56">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.243899479508</Y>
<Z>0.000000000000</Z>
<R00>0.851420164108</R00>
<R01>-0.524484217167</R01>
<R02>0.000000000000</R02>
<R10>0.524484217167</R10>
<R11>0.851420164108</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.L.002</string>
</Properties>
<Item class="Bone" referent="RBX57">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000304506</X>
<Y>0.270152360201</Y>
<Z>-0.000000000000</Z>
<R00>0.989646553993</R00>
<R01>-0.143525853753</R01>
<R02>0.000000000000</R02>
<R10>0.143525853753</R10>
<R11>0.989646553993</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.L.003</string>
</Properties>
<Item class="Bone" referent="RBX58">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000152253</X>
<Y>0.187149211764</Y>
<Z>0.000000000000</Z>
<R00>0.894433498383</R00>
<R01>-0.447200924158</R01>
<R02>0.000000000000</R02>
<R10>0.447200924158</R10>
<R11>0.894433498383</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.L.004</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX59">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000304506</X>
<Y>0.243899479508</Y>
<Z>0.000000000000</Z>
<R00>0.266620993614</R00>
<R01>-0.963801443577</R01>
<R02>0.000000000000</R02>
<R10>0.963801443577</R10>
<R11>0.266620993614</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.L.007</string>
</Properties>
<Item class="Bone" referent="RBX60">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.110501520336</Y>
<Z>-0.000000000000</Z>
<R00>0.988550841808</R00>
<R01>0.150888770819</R01>
<R02>0.000000000000</R02>
<R10>-0.150888770819</R10>
<R11>0.988550841808</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000119209</R22>
</CoordinateFrame>
<string name="Name">wing.L.008</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX61">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000152253</X>
<Y>0.333109617233</Y>
<Z>-0.000000000000</Z>
<R00>-0.117549538612</R00>
<R01>-0.993067026138</R01>
<R02>0.000000000000</R02>
<R10>0.993067026138</R10>
<R11>-0.117549538612</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.L.005</string>
</Properties>
<Item class="Bone" referent="RBX62">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.142741695046</Y>
<Z>0.000000000000</Z>
<R00>0.962819755077</R00>
<R01>-0.270144671202</R01>
<R02>0.000000000000</R02>
<R10>0.270144671202</R10>
<R11>0.962819755077</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.L.006</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX63">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.395011544228</X>
<Y>0.883789420128</Y>
<Z>0.000000097192</Z>
<R00>0.892681062222</R00>
<R01>0.450688928366</R01>
<R02>0.000000000000</R02>
<R10>-0.450688928366</R10>
<R11>0.892681062222</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.R</string>
</Properties>
<Item class="Bone" referent="RBX64">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000152253</X>
<Y>0.333109617233</Y>
<Z>0.000000000000</Z>
<R00>0.918292582035</R00>
<R01>0.395902395248</R01>
<R02>0.000000000000</R02>
<R10>-0.395902395248</R10>
<R11>0.918292582035</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.R.001</string>
</Properties>
<Item class="Bone" referent="RBX65">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.243899479508</Y>
<Z>-0.000000000000</Z>
<R00>0.851420164108</R00>
<R01>0.524484217167</R01>
<R02>0.000000000000</R02>
<R10>-0.524484217167</R10>
<R11>0.851420164108</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.R.002</string>
</Properties>
<Item class="Bone" referent="RBX66">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000304506</X>
<Y>0.270152360201</Y>
<Z>-0.000000000000</Z>
<R00>0.989646553993</R00>
<R01>0.143525853753</R01>
<R02>0.000000000000</R02>
<R10>-0.143525853753</R10>
<R11>0.989646553993</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.R.003</string>
</Properties>
<Item class="Bone" referent="RBX67">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000152253</X>
<Y>0.187149211764</Y>
<Z>0.000000000000</Z>
<R00>0.894433498383</R00>
<R01>0.447200924158</R01>
<R02>0.000000000000</R02>
<R10>-0.447200924158</R10>
<R11>0.894433498383</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.R.004</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX68">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000304506</X>
<Y>0.243899479508</Y>
<Z>-0.000000000000</Z>
<R00>0.266620993614</R00>
<R01>0.963801443577</R01>
<R02>0.000000000000</R02>
<R10>-0.963801443577</R10>
<R11>0.266620993614</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.R.007</string>
</Properties>
<Item class="Bone" referent="RBX69">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.110501520336</Y>
<Z>0.000000000000</Z>
<R00>0.988550841808</R00>
<R01>-0.150888770819</R01>
<R02>0.000000000000</R02>
<R10>0.150888770819</R10>
<R11>0.988550841808</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000119209</R22>
</CoordinateFrame>
<string name="Name">wing.R.008</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX70">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000152253</X>
<Y>0.333109617233</Y>
<Z>0.000000000000</Z>
<R00>-0.117549538612</R00>
<R01>0.993067026138</R01>
<R02>0.000000000000</R02>
<R10>-0.993067026138</R10>
<R11>-0.117549538612</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.R.005</string>
</Properties>
<Item class="Bone" referent="RBX71">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.142741695046</Y>
<Z>-0.000000000000</Z>
<R00>0.962819755077</R00>
<R01>0.270144671202</R01>
<R02>0.000000000000</R02>
<R10>-0.270144671202</R10>
<R11>0.962819755077</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.R.006</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX72">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.073340117931</X>
<Y>-0.427519500256</Y>
<Z>0.000000039955</Z>
<R00>0.000000000000</R00>
<R01>-1.000000000000</R01>
<R02>-0.000000000000</R02>
<R10>-1.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>-1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano</string>
</Properties>
<Item class="Bone" referent="RBX73">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957723558</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.010</string>
</Properties>
<Item class="Bone" referent="RBX74">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957686305</Y>
<Z>-0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.009</string>
</Properties>
<Item class="Bone" referent="RBX75">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957760811</Y>
<Z>0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.008</string>
</Properties>
<Item class="Bone" referent="RBX76">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957723558</Y>
<Z>-0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.007</string>
</Properties>
<Item class="Bone" referent="RBX77">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957686305</Y>
<Z>0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.006</string>
</Properties>
<Item class="Bone" referent="RBX78">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957760811</Y>
<Z>-0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.005</string>
</Properties>
<Item class="Bone" referent="RBX79">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957760811</Y>
<Z>0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.004</string>
</Properties>
<Item class="Bone" referent="RBX80">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957723558</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.003</string>
</Properties>
<Item class="Bone" referent="RBX81">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957723558</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.002</string>
</Properties>
<Item class="Bone" referent="RBX82">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957723558</Y>
<Z>-0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.001</string>
</Properties>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX83">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.073340117931</X>
<Y>-0.528361499310</Y>
<Z>0.000000039956</Z>
<R00>0.000000000000</R00>
<R01>-1.000000000000</R01>
<R02>-0.000000000000</R02>
<R10>-1.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>-1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.011</string>
</Properties>
<Item class="Bone" referent="RBX84">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368886411</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.021</string>
</Properties>
<Item class="Bone" referent="RBX85">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368923664</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.020</string>
</Properties>
<Item class="Bone" referent="RBX86">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368960917</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.019</string>
</Properties>
<Item class="Bone" referent="RBX87">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368923664</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.018</string>
</Properties>
<Item class="Bone" referent="RBX88">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368856609</Y>
<Z>0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.017</string>
</Properties>
<Item class="Bone" referent="RBX89">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368886411</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.016</string>
</Properties>
<Item class="Bone" referent="RBX90">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368960917</Y>
<Z>-0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.015</string>
</Properties>
<Item class="Bone" referent="RBX91">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368960917</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.014</string>
</Properties>
<Item class="Bone" referent="RBX92">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368886411</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.013</string>
</Properties>
<Item class="Bone" referent="RBX93">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368960917</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.012</string>
</Properties>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
<Item class="Folder" referent="RBX94">
<Properties>
<string name="Name">Right</string>
</Properties>
<Item class="Part" referent="RBX95">
<Properties>
<token name="BottomSurface">0</token>
<CoordinateFrame name="CFrame">
<X>3334.278808593750</X>
<Y>84.294357299805</Y>
<Z>1060.664306640625</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<Color3 name="Color">
<R>0.388235300779</R>
<G>0.372549027205</G>
<B>0.384313732386</B>
</Color3>
<bool name="EnableFluidForces">false</bool>
<bool name="Massless">true</bool>
<string name="Name">Handle</string>
<float name="Reflectance">0.400000005960</float>
<Vector3 name="Size">
<X>0.979999899864</X>
<Y>0.800000011921</Y>
<Z>1.270001530647</Z>
</Vector3>
<token name="TopSurface">0</token>
<float name="Transparency">1.000000000000</float>
</Properties>
<Item class="Attachment" referent="RBX96">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.361816406250</X>
<Y>0.081054687500</Y>
<Z>7.412231445312</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Attachment1</string>
</Properties>
</Item>
<Item class="Attachment" referent="RBX97">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000000000</X>
<Y>0.081000000238</Y>
<Z>1.814000010490</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Attachment0</string>
</Properties>
</Item>
<Item class="Trail" referent="RBX98">
<Properties>
<Ref name="Attachment0">RBX97</Ref>
<Ref name="Attachment1">RBX96</Ref>
<ColorSequence name="Color">0 0.0980392 1 0 0 1 0.0980392 1 0 0 </ColorSequence>
<bool name="Enabled">false</bool>
<float name="Lifetime">0.065999999642</float>
<float name="LightEmission">0.300000011921</float>
<NumberSequence name="Transparency">0 0.5 0 1 1 0 </NumberSequence>
<NumberSequence name="WidthScale">0 1 0 0.666667 1 0 1 0.666667 0 </NumberSequence>
</Properties>
</Item>
<Item class="Attachment" referent="RBX99">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.361816406250</X>
<Y>0.081054687500</Y>
<Z>7.745564937592</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Attachment3</string>
</Properties>
</Item>
<Item class="Trail" referent="RBX100">
<Properties>
<Ref name="Attachment0">RBX99</Ref>
<Ref name="Attachment1">RBX96</Ref>
<float name="Brightness">3.000000000000</float>
<ColorSequence name="Color">0 0.0980392 1 0 0 1 0.0980392 1 0 0 </ColorSequence>
<bool name="Enabled">false</bool>
<bool name="FaceCamera">true</bool>
<float name="Lifetime">0.065999999642</float>
<string name="Name">TrailTop</string>
<NumberSequence name="Transparency">0 0 0 1 0 0 </NumberSequence>
<NumberSequence name="WidthScale">0 1 0 1 0 0 </NumberSequence>
</Properties>
</Item>
<Item class="Weld" referent="RBX101">
<Properties>
<CoordinateFrame name="C0">
<X>0.725341796875</X>
<Y>0.078491210938</Y>
<Z>4.771789550781</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX95</Ref>
<Ref name="Part1">RBX102</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX103">
<Properties>
<CoordinateFrame name="C0">
<X>-0.010253906250</X>
<Y>0.078491210938</Y>
<Z>1.017799377441</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX95</Ref>
<Ref name="Part1">RBX104</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX105">
<Properties>
<CoordinateFrame name="C0">
<X>-0.010253906250</X>
<Y>0.078491210938</Y>
<Z>1.180595397949</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX95</Ref>
<Ref name="Part1">RBX106</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX107">
<Properties>
<CoordinateFrame name="C0">
<X>-0.010253906250</X>
<Y>0.078491210938</Y>
<Z>1.177238464355</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX95</Ref>
<Ref name="Part1">RBX108</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX109">
<Properties>
<CoordinateFrame name="C0">
<X>-0.018066406250</X>
<Y>0.078491210938</Y>
<Z>2.336738586426</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX95</Ref>
<Ref name="Part1">RBX110</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX111">
<Properties>
<CoordinateFrame name="C0">
<X>0.622558593750</X>
<Y>0.078491210938</Y>
<Z>0.208061218262</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX95</Ref>
<Ref name="Part1">RBX112</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX113">
<Properties>
<CoordinateFrame name="C0">
<X>0.206787109375</X>
<Y>0.078491210938</Y>
<Z>4.372184753418</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX95</Ref>
<Ref name="Part1">RBX114</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX115">
<Properties>
<CoordinateFrame name="C0">
<X>0.008544921875</X>
<Y>0.078491210938</Y>
<Z>2.977256774902</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX95</Ref>
<Ref name="Part1">RBX116</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX117">
<Properties>
<CoordinateFrame name="C0">
<X>0.125244140625</X>
<Y>0.078491210938</Y>
<Z>4.456687927246</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX95</Ref>
<Ref name="Part1">RBX118</Ref>
</Properties>
</Item>
</Item>
<Item class="Model" referent="RBX119">
<Properties>
<string name="Name">Hidden</string>
<Ref name="PrimaryPart">RBX102</Ref>
</Properties>
<Item class="MeshPart" referent="RBX102">
<Properties>
<CoordinateFrame name="CFrame">
<X>3333.553466796875</X>
<Y>89.066146850586</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<bool name="DoubleSided">true</bool>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>2.106202602386</X>
<Y>3.764638900757</Y>
<Z>0.099380582571</Z>
</Vector3>
<bool name="Massless">true</bool>
<Content name="MeshId"><url>rbxassetid://14892699210</url></Content>
<string name="Name">Plane.001</string>
<SharedString name="PhysicalConfigData">OUZEOEVGREQwNTBEQ0ZGRg==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.735639631748</X>
<Y>-1.628692746162</Y>
<Z>0.000000076126</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>2.690021038055</X>
<Y>4.808159351349</Y>
<Z>0.126927897334</Z>
</Vector3>
</Properties>
<Item class="SurfaceAppearance" referent="RBX120">
<Properties>
<Content name="ColorMap"><url>rbxassetid://14892699277</url></Content>
<Content name="MetalnessMap"><url>rbxassetid://14892699195</url></Content>
<Content name="RoughnessMap"><url>rbxassetid://14892699198</url></Content>
<Content name="TexturePack"><url>rbxassetid://14892699350</url></Content>
</Properties>
</Item>
<Item class="Bone" referent="RBX121">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.735639631748</X>
<Y>-1.628692746162</Y>
<Z>0.000000076126</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
</Properties>
</Item>
<Item class="Bone" referent="RBX122">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.309770852327</X>
<Y>-2.017639398575</Y>
<Z>0.000000011142</Z>
<R00>0.000000000000</R00>
<R01>-1.000000000000</R01>
<R02>0.000000000000</R02>
<R10>1.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.002</string>
</Properties>
<Item class="Bone" referent="RBX123">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000076126</X>
<Y>0.227138221264</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.008</string>
</Properties>
<Item class="Bone" referent="RBX124">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.227138161659</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.007</string>
</Properties>
<Item class="Bone" referent="RBX125">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.227138295770</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.006</string>
</Properties>
<Item class="Bone" referent="RBX126">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.227138221264</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.005</string>
</Properties>
<Item class="Bone" referent="RBX127">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000038063</X>
<Y>0.227138072252</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.004</string>
</Properties>
<Item class="Bone" referent="RBX128">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.227138370275</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.003</string>
</Properties>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
<Item class="Folder" referent="RBX129">
<Properties>
<string name="Name">InitialPoses</string>
</Properties>
</Item>
<Item class="AnimationController" referent="RBX130">
<Properties>
</Properties>
</Item>
</Item>
<Item class="Model" referent="RBX131">
<Properties>
<string name="Name">DarkBlade</string>
<Ref name="PrimaryPart">RBX132</Ref>
</Properties>
<Item class="MeshPart" referent="RBX104">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.289062500000</X>
<Y>85.312156677246</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.972549021244</R>
<G>0.850980401039</G>
<B>0.427450984716</B>
</Color3>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>2.252289772034</X>
<Y>3.205358743668</Y>
<Z>0.279987037182</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">1088</token>
<Content name="MeshId"><url>rbxassetid://14892681677</url></Content>
<string name="Name">gold.002</string>
<SharedString name="PhysicalConfigData">QkI5OUI5QzQwNzhENkJBMA==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.000000000000</X>
<Y>2.125293731689</Y>
<Z>0.000000314022</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>2.876602172852</X>
<Y>4.093852519989</Y>
<Z>0.357596665621</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX133">
<Properties>
<CoordinateFrame name="C0">
<X>0.000000000000</X>
<Y>-2.125293731689</Y>
<Z>-0.000000314022</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">gold.002Motor6D</string>
<Ref name="Part0">RBX132</Ref>
<Ref name="Part1">RBX104</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX106">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.289062500000</X>
<Y>85.474952697754</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.160784319043</R>
<G>0.254901975393</G>
<B>0.317647069693</B>
</Color3>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>0.738909244537</X>
<Y>0.028423666954</Y>
<Z>0.095488116145</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">272</token>
<Content name="MeshId"><url>rbxassetid://14892681641</url></Content>
<string name="Name">gen stone.001</string>
<SharedString name="PhysicalConfigData">NkVDQzAxMkIyNUQ4M0U0MQ==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.000000000000</X>
<Y>1.962501406670</Y>
<Z>0.000000318780</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>0.943727612495</X>
<Y>0.036302428693</Y>
<Z>0.121956482530</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX134">
<Properties>
<CoordinateFrame name="C0">
<X>0.000000000000</X>
<Y>-1.962501406670</Y>
<Z>-0.000000318780</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">gen stone.001Motor6D</string>
<Ref name="Part0">RBX132</Ref>
<Ref name="Part1">RBX106</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX108">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.289062500000</X>
<Y>85.471595764160</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.321568638086</R>
<G>0.486274510622</G>
<B>0.682352960110</B>
</Color3>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>0.127594083548</X>
<Y>0.127594232559</Y>
<Z>0.283168911934</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">288</token>
<Content name="MeshId"><url>rbxassetid://14892681654</url></Content>
<string name="Name">X_Runa.004</string>
<SharedString name="PhysicalConfigData">NDQzRTU0MEM2RDVCRUQ3OA==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.000000014274</X>
<Y>1.965856432915</Y>
<Z>0.000000314022</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>0.162961900234</X>
<Y>0.162962093949</Y>
<Z>0.361660540104</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX135">
<Properties>
<CoordinateFrame name="C0">
<X>-0.000000014274</X>
<Y>-1.965856432915</Y>
<Z>-0.000000314022</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">X_Runa.004Motor6D</string>
<Ref name="Part0">RBX132</Ref>
<Ref name="Part1">RBX108</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX110">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.296875000000</X>
<Y>86.631095886230</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.972549021244</R>
<G>0.850980401039</G>
<B>0.427450984716</B>
</Color3>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>0.770794570446</X>
<Y>0.546346902847</Y>
<Z>0.091825395823</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">1088</token>
<Content name="MeshId"><url>rbxassetid://14892681657</url></Content>
<string name="Name">stage 2 gold.001</string>
<SharedString name="PhysicalConfigData">NDZDMjNDOEMyNDAzOUM2RA==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>-0.007845479064</X>
<Y>0.806358098984</Y>
<Z>0.000000171285</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>0.984451174736</X>
<Y>0.697788834572</Y>
<Z>0.117278486490</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX136">
<Properties>
<CoordinateFrame name="C0">
<X>0.007845479064</X>
<Y>-0.806358098984</Y>
<Z>-0.000000171285</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">stage 2 gold.001Motor6D</string>
<Ref name="Part0">RBX132</Ref>
<Ref name="Part1">RBX110</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX112">
<Properties>
<CoordinateFrame name="CFrame">
<X>3333.656250000000</X>
<Y>84.502418518066</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<bool name="DoubleSided">true</bool>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>1.202444076538</X>
<Y>0.876887917519</Y>
<Z>0.176184043288</Z>
</Vector3>
<bool name="Massless">true</bool>
<Content name="MeshId"><url>rbxassetid://14892681660</url></Content>
<string name="Name">Handle.001</string>
<SharedString name="PhysicalConfigData">OEExNEQxMDFGMEVFRTQ4Rg==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.632851421833</X>
<Y>2.935036659241</Y>
<Z>0.000000485306</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>1.535749673843</X>
<Y>1.119952559471</Y>
<Z>0.225020512938</Z>
</Vector3>
</Properties>
<Item class="SurfaceAppearance" referent="RBX137">
<Properties>
<Content name="ColorMap"><url>rbxassetid://14892681832</url></Content>
<Content name="MetalnessMap"><url>rbxassetid://14892681659</url></Content>
<Content name="RoughnessMap"><url>rbxassetid://14892681680</url></Content>
<Content name="TexturePack"><url>rbxassetid://14892681903</url></Content>
</Properties>
</Item>
<Item class="Motor6D" referent="RBX138">
<Properties>
<CoordinateFrame name="C0">
<X>-0.632851421833</X>
<Y>-2.935036659241</Y>
<Z>-0.000000485306</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">Handle.001Motor6D</string>
<Ref name="Part0">RBX132</Ref>
<Ref name="Part1">RBX112</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX114">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.072021484375</X>
<Y>88.666542053223</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.098039217293</R>
<G>0.152941182256</G>
<B>0.192156866193</B>
</Color3>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>1.063193321228</X>
<Y>4.886424064636</Y>
<Z>0.060299780220</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">272</token>
<Content name="MeshId"><url>rbxassetid://14892681705</url></Content>
<string name="Name">Blade.006</string>
<SharedString name="PhysicalConfigData">RDMzODE3QzEwN0FDOTMzNw==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.216958716512</X>
<Y>-1.229091286659</Y>
<Z>-0.000000197453</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>1.357900023460</X>
<Y>6.240892410278</Y>
<Z>0.077014282346</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX139">
<Properties>
<CoordinateFrame name="C0">
<X>-0.216958716512</X>
<Y>1.229091286659</Y>
<Z>0.000000197453</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">Blade.006Motor6D</string>
<Ref name="Part0">RBX132</Ref>
<Ref name="Part1">RBX114</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX116">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.270263671875</X>
<Y>87.271614074707</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.160784319043</R>
<G>0.254901975393</G>
<B>0.317647069693</B>
</Color3>
<bool name="DoubleSided">true</bool>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>0.590036869049</X>
<Y>5.944418907166</Y>
<Z>0.121931344271</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">272</token>
<Content name="MeshId"><url>rbxassetid://14892681748</url></Content>
<string name="Name">Runes neon.001</string>
<SharedString name="PhysicalConfigData">QjkwMzFDNTlFMDVDMDgxRg==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.018870094791</X>
<Y>0.165842100978</Y>
<Z>0.000000609012</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>0.753589212894</X>
<Y>7.592153072357</Y>
<Z>0.155729502439</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX140">
<Properties>
<CoordinateFrame name="C0">
<X>-0.018870094791</X>
<Y>-0.165842100978</Y>
<Z>-0.000000609012</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">Runes neon.001Motor6D</string>
<Ref name="Part0">RBX132</Ref>
<Ref name="Part1">RBX116</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX118">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.153564453125</X>
<Y>88.751045227051</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.160784319043</R>
<G>0.254901975393</G>
<B>0.317647069693</B>
</Color3>
<bool name="DoubleSided">true</bool>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>1.190712690353</X>
<Y>4.754102706909</Y>
<Z>0.060299754143</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">272</token>
<Content name="MeshId"><url>rbxassetid://14892681684</url></Content>
<string name="Name">Blade.007</string>
<SharedString name="PhysicalConfigData">NkUxNEYxNUI3MTEyMjVBRQ==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.135525465012</X>
<Y>-1.313591122627</Y>
<Z>-0.000000211727</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>1.520766615868</X>
<Y>6.071893692017</Y>
<Z>0.077014245093</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX141">
<Properties>
<CoordinateFrame name="C0">
<X>-0.135525465012</X>
<Y>1.313591122627</Y>
<Z>0.000000211727</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">Blade.007Motor6D</string>
<Ref name="Part0">RBX132</Ref>
<Ref name="Part1">RBX118</Ref>
</Properties>
</Item>
</Item>
<Item class="Folder" referent="RBX142">
<Properties>
<string name="Name">InitialPoses</string>
</Properties>
</Item>
<Item class="AnimationController" referent="RBX143">
<Properties>
</Properties>
</Item>
<Item class="Part" referent="RBX132">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.289062500000</X>
<Y>87.437454223633</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<bool name="Massless">true</bool>
<string name="Name">RootPart</string>
<Vector3 name="Size">
<X>1.000000000000</X>
<Y>1.000000000000</Y>
<Z>1.000000000000</Z>
</Vector3>
<float name="Transparency">1.000000000000</float>
</Properties>
<Item class="Bone" referent="RBX144">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>-2.786742687225</Y>
<Z>-0.000000454018</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
</Properties>
<Item class="Bone" referent="RBX145">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000000000</X>
<Y>0.906219542027</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.002</string>
</Properties>
</Item>
<Item class="Bone" referent="RBX146">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.395011544228</X>
<Y>0.883789420128</Y>
<Z>-0.000000091164</Z>
<R00>0.892681062222</R00>
<R01>-0.450688928366</R01>
<R02>0.000000000000</R02>
<R10>0.450688928366</R10>
<R11>0.892681062222</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.L</string>
</Properties>
<Item class="Bone" referent="RBX147">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000152253</X>
<Y>0.333109617233</Y>
<Z>-0.000000000000</Z>
<R00>0.918292582035</R00>
<R01>-0.395902395248</R01>
<R02>0.000000000000</R02>
<R10>0.395902395248</R10>
<R11>0.918292582035</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.L.001</string>
</Properties>
<Item class="Bone" referent="RBX148">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.243899479508</Y>
<Z>0.000000000000</Z>
<R00>0.851420164108</R00>
<R01>-0.524484217167</R01>
<R02>0.000000000000</R02>
<R10>0.524484217167</R10>
<R11>0.851420164108</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.L.002</string>
</Properties>
<Item class="Bone" referent="RBX149">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000304506</X>
<Y>0.270152360201</Y>
<Z>-0.000000000000</Z>
<R00>0.989646553993</R00>
<R01>-0.143525853753</R01>
<R02>0.000000000000</R02>
<R10>0.143525853753</R10>
<R11>0.989646553993</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.L.003</string>
</Properties>
<Item class="Bone" referent="RBX150">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000152253</X>
<Y>0.187149211764</Y>
<Z>0.000000000000</Z>
<R00>0.894433498383</R00>
<R01>-0.447200924158</R01>
<R02>0.000000000000</R02>
<R10>0.447200924158</R10>
<R11>0.894433498383</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.L.004</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX151">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000304506</X>
<Y>0.243899479508</Y>
<Z>0.000000000000</Z>
<R00>0.266620993614</R00>
<R01>-0.963801443577</R01>
<R02>0.000000000000</R02>
<R10>0.963801443577</R10>
<R11>0.266620993614</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.L.007</string>
</Properties>
<Item class="Bone" referent="RBX152">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.110501520336</Y>
<Z>-0.000000000000</Z>
<R00>0.988550841808</R00>
<R01>0.150888770819</R01>
<R02>0.000000000000</R02>
<R10>-0.150888770819</R10>
<R11>0.988550841808</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000119209</R22>
</CoordinateFrame>
<string name="Name">wing.L.008</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX153">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000152253</X>
<Y>0.333109617233</Y>
<Z>-0.000000000000</Z>
<R00>-0.117549538612</R00>
<R01>-0.993067026138</R01>
<R02>0.000000000000</R02>
<R10>0.993067026138</R10>
<R11>-0.117549538612</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.L.005</string>
</Properties>
<Item class="Bone" referent="RBX154">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.142741695046</Y>
<Z>0.000000000000</Z>
<R00>0.962819755077</R00>
<R01>-0.270144671202</R01>
<R02>0.000000000000</R02>
<R10>0.270144671202</R10>
<R11>0.962819755077</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.L.006</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX155">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.395011544228</X>
<Y>0.883789420128</Y>
<Z>0.000000097192</Z>
<R00>0.892681062222</R00>
<R01>0.450688928366</R01>
<R02>0.000000000000</R02>
<R10>-0.450688928366</R10>
<R11>0.892681062222</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.R</string>
</Properties>
<Item class="Bone" referent="RBX156">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000152253</X>
<Y>0.333109617233</Y>
<Z>0.000000000000</Z>
<R00>0.918292582035</R00>
<R01>0.395902395248</R01>
<R02>0.000000000000</R02>
<R10>-0.395902395248</R10>
<R11>0.918292582035</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.R.001</string>
</Properties>
<Item class="Bone" referent="RBX157">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.243899479508</Y>
<Z>-0.000000000000</Z>
<R00>0.851420164108</R00>
<R01>0.524484217167</R01>
<R02>0.000000000000</R02>
<R10>-0.524484217167</R10>
<R11>0.851420164108</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.R.002</string>
</Properties>
<Item class="Bone" referent="RBX158">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000304506</X>
<Y>0.270152360201</Y>
<Z>-0.000000000000</Z>
<R00>0.989646553993</R00>
<R01>0.143525853753</R01>
<R02>0.000000000000</R02>
<R10>-0.143525853753</R10>
<R11>0.989646553993</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.R.003</string>
</Properties>
<Item class="Bone" referent="RBX159">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000152253</X>
<Y>0.187149211764</Y>
<Z>0.000000000000</Z>
<R00>0.894433498383</R00>
<R01>0.447200924158</R01>
<R02>0.000000000000</R02>
<R10>-0.447200924158</R10>
<R11>0.894433498383</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.R.004</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX160">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000304506</X>
<Y>0.243899479508</Y>
<Z>-0.000000000000</Z>
<R00>0.266620993614</R00>
<R01>0.963801443577</R01>
<R02>0.000000000000</R02>
<R10>-0.963801443577</R10>
<R11>0.266620993614</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.R.007</string>
</Properties>
<Item class="Bone" referent="RBX161">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.110501520336</Y>
<Z>0.000000000000</Z>
<R00>0.988550841808</R00>
<R01>-0.150888770819</R01>
<R02>0.000000000000</R02>
<R10>0.150888770819</R10>
<R11>0.988550841808</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000119209</R22>
</CoordinateFrame>
<string name="Name">wing.R.008</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX162">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000152253</X>
<Y>0.333109617233</Y>
<Z>0.000000000000</Z>
<R00>-0.117549538612</R00>
<R01>0.993067026138</R01>
<R02>0.000000000000</R02>
<R10>-0.993067026138</R10>
<R11>-0.117549538612</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.R.005</string>
</Properties>
<Item class="Bone" referent="RBX163">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.142741695046</Y>
<Z>-0.000000000000</Z>
<R00>0.962819755077</R00>
<R01>0.270144671202</R01>
<R02>0.000000000000</R02>
<R10>-0.270144671202</R10>
<R11>0.962819755077</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.R.006</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX164">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.073340117931</X>
<Y>-0.427519500256</Y>
<Z>0.000000039955</Z>
<R00>0.000000000000</R00>
<R01>-1.000000000000</R01>
<R02>-0.000000000000</R02>
<R10>-1.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>-1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano</string>
</Properties>
<Item class="Bone" referent="RBX165">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957723558</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.010</string>
</Properties>
<Item class="Bone" referent="RBX166">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957686305</Y>
<Z>-0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.009</string>
</Properties>
<Item class="Bone" referent="RBX167">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957760811</Y>
<Z>0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.008</string>
</Properties>
<Item class="Bone" referent="RBX168">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957723558</Y>
<Z>-0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.007</string>
</Properties>
<Item class="Bone" referent="RBX169">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957686305</Y>
<Z>0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.006</string>
</Properties>
<Item class="Bone" referent="RBX170">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957760811</Y>
<Z>-0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.005</string>
</Properties>
<Item class="Bone" referent="RBX171">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957760811</Y>
<Z>0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.004</string>
</Properties>
<Item class="Bone" referent="RBX172">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957723558</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.003</string>
</Properties>
<Item class="Bone" referent="RBX173">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957723558</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.002</string>
</Properties>
<Item class="Bone" referent="RBX174">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957723558</Y>
<Z>-0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.001</string>
</Properties>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX175">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.073340117931</X>
<Y>-0.528361499310</Y>
<Z>0.000000039956</Z>
<R00>0.000000000000</R00>
<R01>-1.000000000000</R01>
<R02>-0.000000000000</R02>
<R10>-1.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>-1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.011</string>
</Properties>
<Item class="Bone" referent="RBX176">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368886411</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.021</string>
</Properties>
<Item class="Bone" referent="RBX177">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368923664</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.020</string>
</Properties>
<Item class="Bone" referent="RBX178">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368960917</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.019</string>
</Properties>
<Item class="Bone" referent="RBX179">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368923664</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.018</string>
</Properties>
<Item class="Bone" referent="RBX180">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368856609</Y>
<Z>0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.017</string>
</Properties>
<Item class="Bone" referent="RBX181">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368886411</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.016</string>
</Properties>
<Item class="Bone" referent="RBX182">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368960917</Y>
<Z>-0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.015</string>
</Properties>
<Item class="Bone" referent="RBX183">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368960917</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.014</string>
</Properties>
<Item class="Bone" referent="RBX184">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368886411</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.013</string>
</Properties>
<Item class="Bone" referent="RBX185">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368960917</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.012</string>
</Properties>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
<Item class="Folder" referent="RBX186">
<Properties>
<string name="Name">Head</string>
</Properties>
<Item class="Part" referent="RBX187">
<Properties>
<token name="BottomSurface">0</token>
<CoordinateFrame name="CFrame">
<X>3334.278808593750</X>
<Y>84.294357299805</Y>
<Z>1060.664306640625</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<Color3 name="Color">
<R>0.388235300779</R>
<G>0.372549027205</G>
<B>0.384313732386</B>
</Color3>
<bool name="EnableFluidForces">false</bool>
<bool name="Massless">true</bool>
<string name="Name">Handle</string>
<float name="Reflectance">0.400000005960</float>
<Vector3 name="Size">
<X>0.979999899864</X>
<Y>0.800000011921</Y>
<Z>1.270001530647</Z>
</Vector3>
<token name="TopSurface">0</token>
<float name="Transparency">1.000000000000</float>
</Properties>
<Item class="Attachment" referent="RBX188">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.361816406250</X>
<Y>0.081054687500</Y>
<Z>7.412231445312</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Attachment1</string>
</Properties>
</Item>
<Item class="Attachment" referent="RBX189">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000000000</X>
<Y>0.081000000238</Y>
<Z>1.814000010490</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Attachment0</string>
</Properties>
</Item>
<Item class="Trail" referent="RBX190">
<Properties>
<Ref name="Attachment0">RBX189</Ref>
<Ref name="Attachment1">RBX188</Ref>
<ColorSequence name="Color">0 0.0980392 1 0 0 1 0.0980392 1 0 0 </ColorSequence>
<bool name="Enabled">false</bool>
<float name="Lifetime">0.065999999642</float>
<float name="LightEmission">0.300000011921</float>
<NumberSequence name="Transparency">0 0.5 0 1 1 0 </NumberSequence>
<NumberSequence name="WidthScale">0 1 0 0.666667 1 0 1 0.666667 0 </NumberSequence>
</Properties>
</Item>
<Item class="Attachment" referent="RBX191">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.361816406250</X>
<Y>0.081054687500</Y>
<Z>7.745564937592</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Attachment3</string>
</Properties>
</Item>
<Item class="Trail" referent="RBX192">
<Properties>
<Ref name="Attachment0">RBX191</Ref>
<Ref name="Attachment1">RBX188</Ref>
<float name="Brightness">3.000000000000</float>
<ColorSequence name="Color">0 0.0980392 1 0 0 1 0.0980392 1 0 0 </ColorSequence>
<bool name="Enabled">false</bool>
<bool name="FaceCamera">true</bool>
<float name="Lifetime">0.065999999642</float>
<string name="Name">TrailTop</string>
<NumberSequence name="Transparency">0 0 0 1 0 0 </NumberSequence>
<NumberSequence name="WidthScale">0 1 0 1 0 0 </NumberSequence>
</Properties>
</Item>
<Item class="Weld" referent="RBX193">
<Properties>
<CoordinateFrame name="C0">
<X>0.725341796875</X>
<Y>0.078491210938</Y>
<Z>4.771789550781</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX187</Ref>
<Ref name="Part1">RBX194</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX195">
<Properties>
<CoordinateFrame name="C0">
<X>-0.010253906250</X>
<Y>0.078491210938</Y>
<Z>1.017799377441</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX187</Ref>
<Ref name="Part1">RBX196</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX197">
<Properties>
<CoordinateFrame name="C0">
<X>-0.010253906250</X>
<Y>0.078491210938</Y>
<Z>1.180595397949</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX187</Ref>
<Ref name="Part1">RBX198</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX199">
<Properties>
<CoordinateFrame name="C0">
<X>-0.010253906250</X>
<Y>0.078491210938</Y>
<Z>1.177238464355</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX187</Ref>
<Ref name="Part1">RBX200</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX201">
<Properties>
<CoordinateFrame name="C0">
<X>-0.018066406250</X>
<Y>0.078491210938</Y>
<Z>2.336738586426</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX187</Ref>
<Ref name="Part1">RBX202</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX203">
<Properties>
<CoordinateFrame name="C0">
<X>0.622558593750</X>
<Y>0.078491210938</Y>
<Z>0.208061218262</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX187</Ref>
<Ref name="Part1">RBX204</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX205">
<Properties>
<CoordinateFrame name="C0">
<X>0.206787109375</X>
<Y>0.078491210938</Y>
<Z>4.372184753418</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX187</Ref>
<Ref name="Part1">RBX206</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX207">
<Properties>
<CoordinateFrame name="C0">
<X>0.008544921875</X>
<Y>0.078491210938</Y>
<Z>2.977256774902</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX187</Ref>
<Ref name="Part1">RBX208</Ref>
</Properties>
</Item>
<Item class="Weld" referent="RBX209">
<Properties>
<CoordinateFrame name="C0">
<X>0.125244140625</X>
<Y>0.078491210938</Y>
<Z>4.456687927246</Z>
<R00>-1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>-0.000000000000</R22>
</CoordinateFrame>
<Ref name="Part0">RBX187</Ref>
<Ref name="Part1">RBX210</Ref>
</Properties>
</Item>
</Item>
<Item class="Model" referent="RBX211">
<Properties>
<string name="Name">Hidden</string>
<Ref name="PrimaryPart">RBX194</Ref>
</Properties>
<Item class="MeshPart" referent="RBX194">
<Properties>
<CoordinateFrame name="CFrame">
<X>3333.553466796875</X>
<Y>89.066146850586</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<bool name="DoubleSided">true</bool>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>2.106202602386</X>
<Y>3.764638900757</Y>
<Z>0.099380582571</Z>
</Vector3>
<bool name="Massless">true</bool>
<Content name="MeshId"><url>rbxassetid://14892699210</url></Content>
<string name="Name">Plane.001</string>
<SharedString name="PhysicalConfigData">OUZEOEVGREQwNTBEQ0ZGRg==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.735639631748</X>
<Y>-1.628692746162</Y>
<Z>0.000000076126</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>2.690021038055</X>
<Y>4.808159351349</Y>
<Z>0.126927897334</Z>
</Vector3>
</Properties>
<Item class="SurfaceAppearance" referent="RBX212">
<Properties>
<Content name="ColorMap"><url>rbxassetid://14892699277</url></Content>
<Content name="MetalnessMap"><url>rbxassetid://14892699195</url></Content>
<Content name="RoughnessMap"><url>rbxassetid://14892699198</url></Content>
<Content name="TexturePack"><url>rbxassetid://14892699350</url></Content>
</Properties>
</Item>
<Item class="Bone" referent="RBX213">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.735639631748</X>
<Y>-1.628692746162</Y>
<Z>0.000000076126</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
</Properties>
</Item>
<Item class="Bone" referent="RBX214">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.309770852327</X>
<Y>-2.017639398575</Y>
<Z>0.000000011142</Z>
<R00>0.000000000000</R00>
<R01>-1.000000000000</R01>
<R02>0.000000000000</R02>
<R10>1.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.002</string>
</Properties>
<Item class="Bone" referent="RBX215">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000076126</X>
<Y>0.227138221264</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.008</string>
</Properties>
<Item class="Bone" referent="RBX216">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.227138161659</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.007</string>
</Properties>
<Item class="Bone" referent="RBX217">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.227138295770</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.006</string>
</Properties>
<Item class="Bone" referent="RBX218">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.227138221264</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.005</string>
</Properties>
<Item class="Bone" referent="RBX219">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000038063</X>
<Y>0.227138072252</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.004</string>
</Properties>
<Item class="Bone" referent="RBX220">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.227138370275</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.003</string>
</Properties>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
<Item class="Folder" referent="RBX221">
<Properties>
<string name="Name">InitialPoses</string>
</Properties>
</Item>
<Item class="AnimationController" referent="RBX222">
<Properties>
</Properties>
</Item>
</Item>
<Item class="Model" referent="RBX223">
<Properties>
<string name="Name">DarkBlade</string>
<Ref name="PrimaryPart">RBX224</Ref>
</Properties>
<Item class="MeshPart" referent="RBX196">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.289062500000</X>
<Y>85.312156677246</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.972549021244</R>
<G>0.850980401039</G>
<B>0.427450984716</B>
</Color3>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>2.252289772034</X>
<Y>3.205358743668</Y>
<Z>0.279987037182</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">1088</token>
<Content name="MeshId"><url>rbxassetid://14892681677</url></Content>
<string name="Name">gold.002</string>
<SharedString name="PhysicalConfigData">QkI5OUI5QzQwNzhENkJBMA==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.000000000000</X>
<Y>2.125293731689</Y>
<Z>0.000000314022</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>2.876602172852</X>
<Y>4.093852519989</Y>
<Z>0.357596665621</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX225">
<Properties>
<CoordinateFrame name="C0">
<X>0.000000000000</X>
<Y>-2.125293731689</Y>
<Z>-0.000000314022</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">gold.002Motor6D</string>
<Ref name="Part0">RBX224</Ref>
<Ref name="Part1">RBX196</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX198">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.289062500000</X>
<Y>85.474952697754</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.160784319043</R>
<G>0.254901975393</G>
<B>0.317647069693</B>
</Color3>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>0.738909244537</X>
<Y>0.028423666954</Y>
<Z>0.095488116145</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">272</token>
<Content name="MeshId"><url>rbxassetid://14892681641</url></Content>
<string name="Name">gen stone.001</string>
<SharedString name="PhysicalConfigData">NkVDQzAxMkIyNUQ4M0U0MQ==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.000000000000</X>
<Y>1.962501406670</Y>
<Z>0.000000318780</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>0.943727612495</X>
<Y>0.036302428693</Y>
<Z>0.121956482530</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX226">
<Properties>
<CoordinateFrame name="C0">
<X>0.000000000000</X>
<Y>-1.962501406670</Y>
<Z>-0.000000318780</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">gen stone.001Motor6D</string>
<Ref name="Part0">RBX224</Ref>
<Ref name="Part1">RBX198</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX200">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.289062500000</X>
<Y>85.471595764160</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.321568638086</R>
<G>0.486274510622</G>
<B>0.682352960110</B>
</Color3>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>0.127594083548</X>
<Y>0.127594232559</Y>
<Z>0.283168911934</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">288</token>
<Content name="MeshId"><url>rbxassetid://14892681654</url></Content>
<string name="Name">X_Runa.004</string>
<SharedString name="PhysicalConfigData">NDQzRTU0MEM2RDVCRUQ3OA==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.000000014274</X>
<Y>1.965856432915</Y>
<Z>0.000000314022</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>0.162961900234</X>
<Y>0.162962093949</Y>
<Z>0.361660540104</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX227">
<Properties>
<CoordinateFrame name="C0">
<X>-0.000000014274</X>
<Y>-1.965856432915</Y>
<Z>-0.000000314022</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">X_Runa.004Motor6D</string>
<Ref name="Part0">RBX224</Ref>
<Ref name="Part1">RBX200</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX202">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.296875000000</X>
<Y>86.631095886230</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.972549021244</R>
<G>0.850980401039</G>
<B>0.427450984716</B>
</Color3>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>0.770794570446</X>
<Y>0.546346902847</Y>
<Z>0.091825395823</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">1088</token>
<Content name="MeshId"><url>rbxassetid://14892681657</url></Content>
<string name="Name">stage 2 gold.001</string>
<SharedString name="PhysicalConfigData">NDZDMjNDOEMyNDAzOUM2RA==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>-0.007845479064</X>
<Y>0.806358098984</Y>
<Z>0.000000171285</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>0.984451174736</X>
<Y>0.697788834572</Y>
<Z>0.117278486490</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX228">
<Properties>
<CoordinateFrame name="C0">
<X>0.007845479064</X>
<Y>-0.806358098984</Y>
<Z>-0.000000171285</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">stage 2 gold.001Motor6D</string>
<Ref name="Part0">RBX224</Ref>
<Ref name="Part1">RBX202</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX204">
<Properties>
<CoordinateFrame name="CFrame">
<X>3333.656250000000</X>
<Y>84.502418518066</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<bool name="DoubleSided">true</bool>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>1.202444076538</X>
<Y>0.876887917519</Y>
<Z>0.176184043288</Z>
</Vector3>
<bool name="Massless">true</bool>
<Content name="MeshId"><url>rbxassetid://14892681660</url></Content>
<string name="Name">Handle.001</string>
<SharedString name="PhysicalConfigData">OEExNEQxMDFGMEVFRTQ4Rg==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.632851421833</X>
<Y>2.935036659241</Y>
<Z>0.000000485306</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>1.535749673843</X>
<Y>1.119952559471</Y>
<Z>0.225020512938</Z>
</Vector3>
</Properties>
<Item class="SurfaceAppearance" referent="RBX229">
<Properties>
<Content name="ColorMap"><url>rbxassetid://14892681832</url></Content>
<Content name="MetalnessMap"><url>rbxassetid://14892681659</url></Content>
<Content name="RoughnessMap"><url>rbxassetid://14892681680</url></Content>
<Content name="TexturePack"><url>rbxassetid://14892681903</url></Content>
</Properties>
</Item>
<Item class="Motor6D" referent="RBX230">
<Properties>
<CoordinateFrame name="C0">
<X>-0.632851421833</X>
<Y>-2.935036659241</Y>
<Z>-0.000000485306</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">Handle.001Motor6D</string>
<Ref name="Part0">RBX224</Ref>
<Ref name="Part1">RBX204</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX206">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.072021484375</X>
<Y>88.666542053223</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.098039217293</R>
<G>0.152941182256</G>
<B>0.192156866193</B>
</Color3>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>1.063193321228</X>
<Y>4.886424064636</Y>
<Z>0.060299780220</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">272</token>
<Content name="MeshId"><url>rbxassetid://14892681705</url></Content>
<string name="Name">Blade.006</string>
<SharedString name="PhysicalConfigData">RDMzODE3QzEwN0FDOTMzNw==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.216958716512</X>
<Y>-1.229091286659</Y>
<Z>-0.000000197453</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>1.357900023460</X>
<Y>6.240892410278</Y>
<Z>0.077014282346</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX231">
<Properties>
<CoordinateFrame name="C0">
<X>-0.216958716512</X>
<Y>1.229091286659</Y>
<Z>0.000000197453</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">Blade.006Motor6D</string>
<Ref name="Part0">RBX224</Ref>
<Ref name="Part1">RBX206</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX208">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.270263671875</X>
<Y>87.271614074707</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.160784319043</R>
<G>0.254901975393</G>
<B>0.317647069693</B>
</Color3>
<bool name="DoubleSided">true</bool>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>0.590036869049</X>
<Y>5.944418907166</Y>
<Z>0.121931344271</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">272</token>
<Content name="MeshId"><url>rbxassetid://14892681748</url></Content>
<string name="Name">Runes neon.001</string>
<SharedString name="PhysicalConfigData">QjkwMzFDNTlFMDVDMDgxRg==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.018870094791</X>
<Y>0.165842100978</Y>
<Z>0.000000609012</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>0.753589212894</X>
<Y>7.592153072357</Y>
<Z>0.155729502439</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX232">
<Properties>
<CoordinateFrame name="C0">
<X>-0.018870094791</X>
<Y>-0.165842100978</Y>
<Z>-0.000000609012</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">Runes neon.001Motor6D</string>
<Ref name="Part0">RBX224</Ref>
<Ref name="Part1">RBX208</Ref>
</Properties>
</Item>
</Item>
<Item class="MeshPart" referent="RBX210">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.153564453125</X>
<Y>88.751045227051</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<Color3 name="Color">
<R>0.160784319043</R>
<G>0.254901975393</G>
<B>0.317647069693</B>
</Color3>
<bool name="DoubleSided">true</bool>
<bool name="HasSkinnedMesh">true</bool>
<Vector3 name="InitialSize">
<X>1.190712690353</X>
<Y>4.754102706909</Y>
<Z>0.060299754143</Z>
</Vector3>
<bool name="Massless">true</bool>
<token name="Material">272</token>
<Content name="MeshId"><url>rbxassetid://14892681684</url></Content>
<string name="Name">Blade.007</string>
<SharedString name="PhysicalConfigData">NkUxNEYxNUI3MTEyMjVBRQ==</SharedString>
<BinaryString name="PhysicsData"><![CDATA[]]></BinaryString>
<CoordinateFrame name="PivotOffset">
<X>0.135525465012</X>
<Y>-1.313591122627</Y>
<Z>-0.000000211727</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-1.000000000000</R12>
<R20>0.000000000000</R20>
<R21>1.000000000000</R21>
<R22>0.000000000000</R22>
</CoordinateFrame>
<Vector3 name="Size">
<X>1.520766615868</X>
<Y>6.071893692017</Y>
<Z>0.077014245093</Z>
</Vector3>
</Properties>
<Item class="Motor6D" referent="RBX233">
<Properties>
<CoordinateFrame name="C0">
<X>-0.135525465012</X>
<Y>1.313591122627</Y>
<Z>0.000000211727</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<float name="MaxVelocity">0.100000001490</float>
<string name="Name">Blade.007Motor6D</string>
<Ref name="Part0">RBX224</Ref>
<Ref name="Part1">RBX210</Ref>
</Properties>
</Item>
</Item>
<Item class="Folder" referent="RBX234">
<Properties>
<string name="Name">InitialPoses</string>
</Properties>
</Item>
<Item class="AnimationController" referent="RBX235">
<Properties>
</Properties>
</Item>
<Item class="Part" referent="RBX224">
<Properties>
<CoordinateFrame name="CFrame">
<X>3334.289062500000</X>
<Y>87.437454223633</Y>
<Z>1060.742797851562</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<bool name="CanCollide">false</bool>
<bool name="CanQuery">false</bool>
<bool name="CanTouch">false</bool>
<bool name="Massless">true</bool>
<string name="Name">RootPart</string>
<Vector3 name="Size">
<X>1.000000000000</X>
<Y>1.000000000000</Y>
<Z>1.000000000000</Z>
</Vector3>
<float name="Transparency">1.000000000000</float>
</Properties>
<Item class="Bone" referent="RBX236">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>-2.786742687225</Y>
<Z>-0.000000454018</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
</Properties>
<Item class="Bone" referent="RBX237">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000000000</X>
<Y>0.906219542027</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">Bone.002</string>
</Properties>
</Item>
<Item class="Bone" referent="RBX238">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.395011544228</X>
<Y>0.883789420128</Y>
<Z>-0.000000091164</Z>
<R00>0.892681062222</R00>
<R01>-0.450688928366</R01>
<R02>0.000000000000</R02>
<R10>0.450688928366</R10>
<R11>0.892681062222</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.L</string>
</Properties>
<Item class="Bone" referent="RBX239">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000152253</X>
<Y>0.333109617233</Y>
<Z>-0.000000000000</Z>
<R00>0.918292582035</R00>
<R01>-0.395902395248</R01>
<R02>0.000000000000</R02>
<R10>0.395902395248</R10>
<R11>0.918292582035</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.L.001</string>
</Properties>
<Item class="Bone" referent="RBX240">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.243899479508</Y>
<Z>0.000000000000</Z>
<R00>0.851420164108</R00>
<R01>-0.524484217167</R01>
<R02>0.000000000000</R02>
<R10>0.524484217167</R10>
<R11>0.851420164108</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.L.002</string>
</Properties>
<Item class="Bone" referent="RBX241">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000304506</X>
<Y>0.270152360201</Y>
<Z>-0.000000000000</Z>
<R00>0.989646553993</R00>
<R01>-0.143525853753</R01>
<R02>0.000000000000</R02>
<R10>0.143525853753</R10>
<R11>0.989646553993</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.L.003</string>
</Properties>
<Item class="Bone" referent="RBX242">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000152253</X>
<Y>0.187149211764</Y>
<Z>0.000000000000</Z>
<R00>0.894433498383</R00>
<R01>-0.447200924158</R01>
<R02>0.000000000000</R02>
<R10>0.447200924158</R10>
<R11>0.894433498383</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.L.004</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX243">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000304506</X>
<Y>0.243899479508</Y>
<Z>0.000000000000</Z>
<R00>0.266620993614</R00>
<R01>-0.963801443577</R01>
<R02>0.000000000000</R02>
<R10>0.963801443577</R10>
<R11>0.266620993614</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.L.007</string>
</Properties>
<Item class="Bone" referent="RBX244">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.110501520336</Y>
<Z>-0.000000000000</Z>
<R00>0.988550841808</R00>
<R01>0.150888770819</R01>
<R02>0.000000000000</R02>
<R10>-0.150888770819</R10>
<R11>0.988550841808</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000119209</R22>
</CoordinateFrame>
<string name="Name">wing.L.008</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX245">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000152253</X>
<Y>0.333109617233</Y>
<Z>-0.000000000000</Z>
<R00>-0.117549538612</R00>
<R01>-0.993067026138</R01>
<R02>0.000000000000</R02>
<R10>0.993067026138</R10>
<R11>-0.117549538612</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.L.005</string>
</Properties>
<Item class="Bone" referent="RBX246">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.142741695046</Y>
<Z>0.000000000000</Z>
<R00>0.962819755077</R00>
<R01>-0.270144671202</R01>
<R02>0.000000000000</R02>
<R10>0.270144671202</R10>
<R11>0.962819755077</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.L.006</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX247">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.395011544228</X>
<Y>0.883789420128</Y>
<Z>0.000000097192</Z>
<R00>0.892681062222</R00>
<R01>0.450688928366</R01>
<R02>0.000000000000</R02>
<R10>-0.450688928366</R10>
<R11>0.892681062222</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.R</string>
</Properties>
<Item class="Bone" referent="RBX248">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000152253</X>
<Y>0.333109617233</Y>
<Z>0.000000000000</Z>
<R00>0.918292582035</R00>
<R01>0.395902395248</R01>
<R02>0.000000000000</R02>
<R10>-0.395902395248</R10>
<R11>0.918292582035</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.R.001</string>
</Properties>
<Item class="Bone" referent="RBX249">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.243899479508</Y>
<Z>-0.000000000000</Z>
<R00>0.851420164108</R00>
<R01>0.524484217167</R01>
<R02>0.000000000000</R02>
<R10>-0.524484217167</R10>
<R11>0.851420164108</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.R.002</string>
</Properties>
<Item class="Bone" referent="RBX250">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000304506</X>
<Y>0.270152360201</Y>
<Z>-0.000000000000</Z>
<R00>0.989646553993</R00>
<R01>0.143525853753</R01>
<R02>0.000000000000</R02>
<R10>-0.143525853753</R10>
<R11>0.989646553993</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.R.003</string>
</Properties>
<Item class="Bone" referent="RBX251">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000152253</X>
<Y>0.187149211764</Y>
<Z>0.000000000000</Z>
<R00>0.894433498383</R00>
<R01>0.447200924158</R01>
<R02>0.000000000000</R02>
<R10>-0.447200924158</R10>
<R11>0.894433498383</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>0.999999940395</R22>
</CoordinateFrame>
<string name="Name">wing.R.004</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX252">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.000000304506</X>
<Y>0.243899479508</Y>
<Z>-0.000000000000</Z>
<R00>0.266620993614</R00>
<R01>0.963801443577</R01>
<R02>0.000000000000</R02>
<R10>-0.963801443577</R10>
<R11>0.266620993614</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.R.007</string>
</Properties>
<Item class="Bone" referent="RBX253">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.110501520336</Y>
<Z>0.000000000000</Z>
<R00>0.988550841808</R00>
<R01>-0.150888770819</R01>
<R02>0.000000000000</R02>
<R10>0.150888770819</R10>
<R11>0.988550841808</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000119209</R22>
</CoordinateFrame>
<string name="Name">wing.R.008</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX254">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000152253</X>
<Y>0.333109617233</Y>
<Z>0.000000000000</Z>
<R00>-0.117549538612</R00>
<R01>0.993067026138</R01>
<R02>0.000000000000</R02>
<R10>-0.993067026138</R10>
<R11>-0.117549538612</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.R.005</string>
</Properties>
<Item class="Bone" referent="RBX255">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.142741695046</Y>
<Z>-0.000000000000</Z>
<R00>0.962819755077</R00>
<R01>0.270144671202</R01>
<R02>0.000000000000</R02>
<R10>-0.270144671202</R10>
<R11>0.962819755077</R11>
<R12>-0.000000000000</R12>
<R20>-0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">wing.R.006</string>
</Properties>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX256">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.073340117931</X>
<Y>-0.427519500256</Y>
<Z>0.000000039955</Z>
<R00>0.000000000000</R00>
<R01>-1.000000000000</R01>
<R02>-0.000000000000</R02>
<R10>-1.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>-1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano</string>
</Properties>
<Item class="Bone" referent="RBX257">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957723558</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.010</string>
</Properties>
<Item class="Bone" referent="RBX258">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957686305</Y>
<Z>-0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.009</string>
</Properties>
<Item class="Bone" referent="RBX259">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957760811</Y>
<Z>0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.008</string>
</Properties>
<Item class="Bone" referent="RBX260">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957723558</Y>
<Z>-0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.007</string>
</Properties>
<Item class="Bone" referent="RBX261">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957686305</Y>
<Z>0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.006</string>
</Properties>
<Item class="Bone" referent="RBX262">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957760811</Y>
<Z>-0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.005</string>
</Properties>
<Item class="Bone" referent="RBX263">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957760811</Y>
<Z>0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.004</string>
</Properties>
<Item class="Bone" referent="RBX264">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957723558</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.003</string>
</Properties>
<Item class="Bone" referent="RBX265">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957723558</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.002</string>
</Properties>
<Item class="Bone" referent="RBX266">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.090957723558</Y>
<Z>-0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.001</string>
</Properties>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
<Item class="Bone" referent="RBX267">
<Properties>
<CoordinateFrame name="CFrame">
<X>-0.073340117931</X>
<Y>-0.528361499310</Y>
<Z>0.000000039956</Z>
<R00>0.000000000000</R00>
<R01>-1.000000000000</R01>
<R02>-0.000000000000</R02>
<R10>-1.000000000000</R10>
<R11>0.000000000000</R11>
<R12>-0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>-1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.011</string>
</Properties>
<Item class="Bone" referent="RBX268">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368886411</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.021</string>
</Properties>
<Item class="Bone" referent="RBX269">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368923664</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.020</string>
</Properties>
<Item class="Bone" referent="RBX270">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368960917</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.019</string>
</Properties>
<Item class="Bone" referent="RBX271">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368923664</Y>
<Z>-0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.018</string>
</Properties>
<Item class="Bone" referent="RBX272">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368856609</Y>
<Z>0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.017</string>
</Properties>
<Item class="Bone" referent="RBX273">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368886411</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.016</string>
</Properties>
<Item class="Bone" referent="RBX274">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368960917</Y>
<Z>-0.000000000001</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.015</string>
</Properties>
<Item class="Bone" referent="RBX275">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368960917</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.014</string>
</Properties>
<Item class="Bone" referent="RBX276">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368886411</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.013</string>
</Properties>
<Item class="Bone" referent="RBX277">
<Properties>
<CoordinateFrame name="CFrame">
<X>0.000000000000</X>
<Y>0.118368960917</Y>
<Z>0.000000000000</Z>
<R00>1.000000000000</R00>
<R01>0.000000000000</R01>
<R02>0.000000000000</R02>
<R10>0.000000000000</R10>
<R11>1.000000000000</R11>
<R12>0.000000000000</R12>
<R20>0.000000000000</R20>
<R21>0.000000000000</R21>
<R22>1.000000000000</R22>
</CoordinateFrame>
<string name="Name">pano.012</string>
</Properties>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
</Item>
<SharedStrings>
<SharedString md5="NkUxNEYxNUI3MTEyMjVBRQ==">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</SharedString>
<SharedString md5="NDQzRTU0MEM2RDVCRUQ3OA==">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</SharedString>
<SharedString md5="RDMzODE3QzEwN0FDOTMzNw==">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</SharedString>
<SharedString md5="NkVDQzAxMkIyNUQ4M0U0MQ==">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</SharedString>
<SharedString md5="NDZDMjNDOEMyNDAzOUM2RA==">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AAAAGgAAAAAAAAAaAAAAGAAAAAAAAAAYAAAAFwAAAAAAAAAXAAAAEgAAAAAAAAASAAAACQAAAAAAAAAJAAAABAAAAAAAAAAEAAAAAQAAAAEAAAAFAAAABgAAAAEAAAAGAAAABwAAAAEAAAAHAAAADwAAAAEAAAAPAAAACAAAAAEAAAAIAAAACgAAAAEAAAAKAAAAAgAAAAEAAAAEAAAACQAAAAEAAAAJAAAABQAAAAMAAAAKAAAACAAAAAMAAAAIAAAACwAAAAUAAAAMAAAABgAAAAUAAAAJAAAADAAAAAYAAAAMAAAADQAAAAYAAAANAAAAFAAAAAYAAAAUAAAADgAAAAYAAAAOAAAADwAAAAYAAAAPAAAABwAAAAgAAAAPAAAADgAAAAgAAAAOAAAAEAAAAAgAAAAQAAAAEQAAAAgAAAARAAAACwAAAAkAAAASAAAADQAAAAkAAAANAAAADAAAAA0AAAASAAAAEwAAAA0AAAATAAAAGQAAAA0AAAAZAAAAFAAAAA4AAAAUAAAAFQAAAA4AAAAVAAAAEAAAABAAAAAVAAAAEQAAABEAAAAVAAAAFAAAABEAAAAUAAAAFgAAABIAAAAXAAAAEwAAABMAAAAXAAAAGAAAABMAAAAYAAAAGQAAABQAAAAZAAAAFgAAABYAAAAZAAAAGgAAABgAAAAaAAAAGQAAAA==</SharedString>
<SharedString md5="OEExNEQxMDFGMEVFRTQ4Rg==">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AAAACwAAAAQAAAAAAAAABAAAAAUAAAAAAAAABQAAAAEAAAABAAAABQAAAAYAAAABAAAABgAAAAcAAAABAAAABwAAAAgAAAABAAAACAAAAAIAAAACAAAACAAAAAkAAAACAAAACQAAAAMAAAADAAAACQAAAAoAAAAEAAAACwAAAAUAAAAFAAAACwAAAAwAAAAFAAAADAAAAA0AAAAFAAAADQAAAA4AAAAFAAAADgAAAAYAAAAGAAAADgAAAA0AAAAGAAAADQAAABcAAAAGAAAAFwAAABsAAAAGAAAAGwAAABgAAAAGAAAAGAAAABIAAAAGAAAAEgAAABEAAAAGAAAAEQAAABAAAAAGAAAAEAAAAA8AAAAGAAAADwAAAAgAAAAGAAAACAAAAAcAAAAIAAAADwAAAAkAAAAJAAAADwAAABAAAAAJAAAAEAAAABEAAAAJAAAAEQAAABIAAAAJAAAAEgAAABMAAAAJAAAAEwAAABQAAAAJAAAAFAAAAAoAAAALAAAAFQAAABYAAAALAAAAFgAAAAwAAAAMAAAAFgAAAA0AAAANAAAAFgAAABcAAAASAAAAGAAAABkAAAASAAAAGQAAABMAAAATAAAAGQAAABoAAAATAAAAGgAAABQAAAAVAAAAGgAAABYAAAAWAAAAGgAAABkAAAAWAAAAGQAAABsAAAAWAAAAGwAAABcAAAAYAAAAGwAAABkAAAA=</SharedString>
<SharedString md5="OUZEOEVGREQwNTBEQ0ZGRg==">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AAAABAAAAAUAAAAAAAAABQAAAAYAAAAAAAAABgAAAAcAAAAAAAAABwAAAAgAAAAAAAAACAAAAAkAAAAAAAAACQAAAAoAAAAAAAAACgAAAAsAAAAAAAAACwAAAAwAAAAAAAAADAAAAA0AAAAAAAAADQAAAA4AAAAAAAAADgAAAAEAAAABAAAADgAAAA8AAAABAAAADwAAABAAAAABAAAAEAAAAAIAAAACAAAAEAAAABEAAAACAAAAEQAAAAMAAAADAAAAEQAAABIAAAADAAAAEgAAABMAAAADAAAAEwAAAAQAAAAEAAAAEwAAABQAAAAEAAAAFAAAAAUAAAAFAAAAFAAAAAYAAAAGAAAAFAAAABUAAAAGAAAAFQAAABYAAAAGAAAAFgAAAAcAAAAHAAAAFgAAABcAAAAHAAAAFwAAAAgAAAAIAAAAFwAAABgAAAAIAAAAGAAAAAkAAAAJAAAAGAAAAAoAAAAKAAAAGAAAABkAAAAKAAAAGQAAABoAAAAKAAAAGgAAABsAAAAKAAAAGwAAAAsAAAALAAAAGwAAABwAAAALAAAAHAAAAAwAAAAMAAAAHAAAAA0AAAANAAAAHAAAAB0AAAANAAAAHQAAAB4AAAANAAAAHgAAAA8AAAANAAAADwAAAA4AAAAPAAAAHgAAAB0AAAAPAAAAHQAAABwAAAAPAAAAHAAAABsAAAAPAAAAGwAAABoAAAAPAAAAGgAAABkAAAAPAAAAGQAAABgAAAAPAAAAGAAAACAAAAAPAAAAIAAAAB8AAAAPAAAAHwAAABAAAAAQAAAAHwAAACAAAAAQAAAAIAAAABcAAAAQAAAAFwAAABYAAAAQAAAAFgAAABUAAAAQAAAAFQAAABQAAAAQAAAAFAAAABMAAAAQAAAAEwAAABIAAAAQAAAAEgAAABEAAAAXAAAAIAAAABgAAAA=</SharedString>
<SharedString md5="QjkwMzFDNTlFMDVDMDgxRg==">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</SharedString>
<SharedString md5="QkI5OUI5QzQwNzhENkJBMA==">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AAAAJQAAABkAAAAAAAAAGQAAAA4AAAAAAAAADgAAAAgAAAAAAAAACAAAAAIAAAAAAAAAAgAAAAMAAAAAAAAAAwAAAAQAAAAAAAAABAAAAA8AAAAAAAAADwAAAAUAAAAAAAAABQAAAAEAAAABAAAABQAAAAYAAAABAAAABgAAAAcAAAACAAAACAAAAAMAAAADAAAACQAAAAoAAAADAAAACgAAAAsAAAADAAAACwAAAAwAAAADAAAADAAAAA0AAAADAAAADQAAAAQAAAADAAAACAAAAA4AAAADAAAADgAAAAkAAAAEAAAADQAAAA8AAAAFAAAADwAAAA0AAAAFAAAADQAAAAYAAAAGAAAAEAAAAAcAAAAGAAAADQAAAAwAAAAGAAAADAAAABEAAAAGAAAAEQAAABIAAAAGAAAAEgAAABMAAAAGAAAAEwAAABQAAAAGAAAAFAAAABAAAAAJAAAADgAAABoAAAAJAAAAGgAAABUAAAAJAAAAFQAAAAoAAAAKAAAAFQAAABYAAAAKAAAAFgAAABcAAAAKAAAAFwAAABgAAAAKAAAAGAAAAAsAAAALAAAAGAAAACQAAAALAAAAJAAAACMAAAALAAAAIwAAACIAAAALAAAAIgAAACgAAAALAAAAKAAAACcAAAALAAAAJwAAACYAAAALAAAAJgAAABsAAAALAAAAGwAAABEAAAALAAAAEQAAAAwAAAAOAAAAGQAAABYAAAAOAAAAFgAAABoAAAARAAAAGwAAABIAAAASAAAAGwAAABwAAAASAAAAHAAAAB0AAAASAAAAHQAAAB4AAAASAAAAHgAAAB8AAAASAAAAHwAAABQAAAASAAAAFAAAABMAAAAUAAAAHwAAAB0AAAAUAAAAHQAAACAAAAAVAAAAGgAAABYAAAAWAAAAIQAAACIAAAAWAAAAIgAAABcAAAAWAAAAGQAAACEAAAAXAAAAIgAAACMAAAAXAAAAIwAAACQAAAAXAAAAJAAAABgAAAAZAAAAJQAAACEAAAAbAAAAJgAAABwAAAAcAAAAJgAAACcAAAAcAAAAJwAAACgAAAAcAAAAKAAAAB0AAAAdAAAAKAAAACkAAAAdAAAAKQAAACAAAAAdAAAAHwAAAB4AAAAgAAAAKQAAACoAAAAhAAAAKwAAACIAAAAhAAAAJQAAACwAAAAhAAAALAAAACsAAAAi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</SharedString>
</SharedStrings>
</roblox>]=]
