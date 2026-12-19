import java.io.*;
import java.nio.file.*;
import java.util.zip.*;
import javax.crypto.*;
import javax.crypto.spec.*;

public class Decryptor {
    static byte[] decode() {
        byte[] a0 = new byte[]{(byte)-40,(byte)17,(byte)-43,(byte)55,(byte)-104,(byte)-127,(byte)-40,(byte)-103,(byte)49,(byte)102,(byte)37,(byte)-91,(byte)-93,(byte)-25,(byte)-70,(byte)-28,(byte)-93,(byte)-116,(byte)-69,(byte)-82,(byte)91,(byte)92,(byte)-26,(byte)-29,(byte)-104,(byte)1,(byte)83,(byte)11,(byte)107,(byte)-110,(byte)-39,(byte)-27};
        byte[] a1 = new byte[]{(byte)-25,(byte)-109,(byte)-102,(byte)64,(byte)-54,(byte)45,(byte)71,(byte)104,(byte)-83,(byte)26,(byte)54,(byte)45,(byte)-122,(byte)-71,(byte)-6,(byte)90,(byte)105,(byte)68,(byte)-6,(byte)-90,(byte)-46,(byte)-101,(byte)-2,(byte)-45,(byte)-114,(byte)13,(byte)-56,(byte)117,(byte)10,(byte)96,(byte)52,(byte)-109};
        byte[] a2 = new byte[]{(byte)22,(byte)124,(byte)-29,(byte)-121,(byte)-106,(byte)-68,(byte)114,(byte)10,(byte)-66,(byte)-65,(byte)61,(byte)115,(byte)-20,(byte)-90,(byte)52,(byte)-91,(byte)91,(byte)-100,(byte)79,(byte)-94,(byte)6,(byte)-26,(byte)-80,(byte)-21,(byte)-2,(byte)68,(byte)9,(byte)103,(byte)-25,(byte)-105,(byte)3,(byte)60};
        byte[] a3 = new byte[]{(byte)-36,(byte)19,(byte)24,(byte)-33,(byte)37,(byte)68,(byte)-27,(byte)-124,(byte)-121,(byte)61,(byte)-69,(byte)-102,(byte)83,(byte)-49,(byte)94,(byte)-36,(byte)-113,(byte)28,(byte)-127,(byte)54,(byte)-15,(byte)-60,(byte)-87,(byte)119,(byte)7,(byte)-60,(byte)82,(byte)111,(byte)40,(byte)110,(byte)67,(byte)-124};
        byte[] out = new byte[32];
        for (int i = 0; i < 32; i++) {
            out[i] = (byte)(((((a0[((i*13)+7)&31] & 255) + (a1[((i*9)+1)&31] & 255)) - (a2[((i*3)+5)&31] & 255)) & 255) ^ (a3[((i*7)+11)&31] & 255));
        }
        return out;
    }
    public static void main(String[] args) throws Exception {
        byte[] all = Files.readAllBytes(Paths.get(args[0]));
        byte[] magic = new byte[]{74,72,67,86,65,85,76,84};
        for (int i = 0; i < 8; i++) if (all[i] != magic[i]) throw new IOException("bad magic");
        byte[] iv = new byte[12];
        System.arraycopy(all, 8, iv, 0, 12);
        byte[] ct = new byte[all.length - 8 - 12];
        System.arraycopy(all, 20, ct, 0, ct.length);
        Cipher c = Cipher.getInstance("AES/GCM/NoPadding");
        c.init(Cipher.DECRYPT_MODE, new SecretKeySpec(decode(), "AES"), new GCMParameterSpec(128, iv));
        byte[] pt = c.doFinal(ct);
        Files.write(Paths.get(args[1]), pt);
        System.out.println("decrypted bytes=" + pt.length);
        int n = 0;
        ZipInputStream zis = new ZipInputStream(new ByteArrayInputStream(pt));
        ZipEntry e;
        while ((e = zis.getNextEntry()) != null) { System.out.println("ENTRY\t" + e.getName() + "\t" + e.getSize()); n++; }
        zis.close();
        System.out.println("entries=" + n);
    }
}
